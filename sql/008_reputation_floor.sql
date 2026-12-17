USE [StudentAccommodationBookingDB];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- Giới hạn điểm uy tín ở 0; sự kiện vi phạm vẫn được lưu khi không còn điểm để trừ.
UPDATE dbo.WEEKLY_REPUTATION
SET current_score = 0, booking_blocked = 0
WHERE current_score < 0;
GO

CREATE OR ALTER PROCEDURE [dbo].[usp_RecordPenalty]
    @source_type VARCHAR(30), @source_id BIGINT, @actor_account_id INT,
    @manual_delta INT=NULL, @notes NVARCHAR(300)=NULL,
    @month_start DATETIME2(0)=NULL, @month_end DATETIME2(0)=NULL
AS
BEGIN
  SET NOCOUNT ON; SET XACT_ABORT ON;
  BEGIN TRAN;
    DECLARE @student INT,@at DATETIME2(0),@delta INT,@late INT,@policy INT,
      @weekly BIGINT,@event_type VARCHAR(40),@reason VARCHAR(50),@initial INT,
      @monthlyInitial INT,@currentScore INT;
    IF @source_type='ATTENDANCE'
    BEGIN
      SELECT @student=b.student_id,@at=COALESCE(a.actual_checkin_at,a.recorded_at),@late=a.late_minutes,
        @event_type=CASE WHEN a.outcome='NO_SHOW' THEN 'NO_SHOW' ELSE 'LATE_CHECKIN' END
      FROM dbo.ATTENDANCE a JOIN dbo.BOOKING b ON b.booking_id=a.booking_id WHERE a.attendance_id=@source_id;
      IF @student IS NULL THROW 51010, 'Attendance not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE attendance_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
      IF NOT EXISTS (SELECT 1 FROM dbo.ATTENDANCE a JOIN dbo.BOOKING b ON b.booking_id=a.booking_id
         WHERE a.attendance_id=@source_id AND b.booking_status IN ('APPROVED','COMPLETED'))
        THROW 51012, 'Booking status is not eligible for a penalty.', 1;
    END
    ELSE IF @source_type='CHECKOUT'
    BEGIN
      SELECT @student=b.student_id,@at=c.actual_checkout_at,@late=c.late_minutes,@event_type='LATE_CHECKOUT'
      FROM dbo.CHECKOUT c JOIN dbo.BOOKING b ON b.booking_id=c.booking_id WHERE c.checkout_id=@source_id;
      IF @student IS NULL OR @at IS NULL THROW 51013, 'Completed checkout not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE checkout_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
    END
    ELSE IF @source_type='ASSET_INCIDENT'
    BEGIN
      SELECT @student=b.student_id,@at=i.reviewed_at,@event_type='MISSING_ASSET'
      FROM dbo.ASSET_INCIDENT i JOIN dbo.INSPECTION_ITEM it ON it.inspection_item_id=i.inspection_item_id
       JOIN dbo.INSPECTION p ON p.inspection_id=it.inspection_id
       JOIN dbo.BOOKING b ON b.booking_id=p.booking_id
      WHERE i.incident_id=@source_id AND p.phase='OUT' AND it.observed_state='MISSING'
        AND i.incident_type='MISSING' AND i.review_status='CONFIRMED' AND i.verified_missing=1;
      IF @student IS NULL THROW 51014, 'Confirmed missing item at checkout not found.', 1;
      IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE incident_id=@source_id) THROW 51011, 'Penalty already recorded.', 1;
    END
    ELSE THROW 51015, 'Source type must be ATTENDANCE, CHECKOUT or ASSET_INCIDENT.', 1;
    SELECT TOP (1) @policy=policy_id,@initial=weekly_initial_score,@monthlyInitial=monthly_initial_score,
      @delta=CASE @event_type
        WHEN 'NO_SHOW' THEN no_show_delta
        WHEN 'LATE_CHECKIN' THEN CASE WHEN @late>30 THEN checkin_over30m_delta WHEN @late>20 THEN checkin_20m_delta WHEN @late>10 THEN checkin_15m_delta ELSE 0 END
        WHEN 'LATE_CHECKOUT' THEN CASE WHEN @late>checkout_interval_min
          THEN CASE WHEN ((@late-1)/checkout_interval_min)*checkout_delta<checkout_cap_delta THEN checkout_cap_delta
                    ELSE ((@late-1)/checkout_interval_min)*checkout_delta END ELSE 0 END
        WHEN 'MISSING_ASSET' THEN missing_item_delta END,
      @reason=CASE @event_type WHEN 'NO_SHOW' THEN 'NO_SHOW' WHEN 'LATE_CHECKIN' THEN 'LATE_CHECKIN'
        WHEN 'LATE_CHECKOUT' THEN 'LATE_CHECKOUT' ELSE 'MISSING_ITEM' END
    FROM dbo.POLICY WHERE effective_from<=@at AND (effective_to IS NULL OR effective_to>@at)
    ORDER BY effective_from DESC,policy_id DESC;
    IF @policy IS NULL THROW 51016, 'No policy effective at the event time.', 1;
    IF @event_type='NO_SHOW' AND NOT EXISTS (
      SELECT 1 FROM dbo.POLICY p JOIN dbo.ATTENDANCE a ON a.attendance_id=@source_id
      JOIN dbo.BOOKING b ON b.booking_id=a.booking_id WHERE p.policy_id=@policy
        AND p.no_show_cutoff_min IS NOT NULL AND a.recorded_at>=DATEADD(MINUTE,p.no_show_cutoff_min,b.start_at))
        THROW 51017, 'No-show cutoff has not passed.', 1;
    IF @delta=0 THROW 51018, 'This event does not qualify for a penalty.', 1;
    IF @month_start IS NULL OR @month_end IS NULL
    BEGIN
      -- Fallback for direct SQL callers. Application calls pass machine-local month bounds.
      DECLARE @localAt DATETIME2(0)=DATEADD(HOUR,7,@at);
      DECLARE @localMonth DATE=DATEFROMPARTS(YEAR(@localAt),MONTH(@localAt),1);
      SET @month_start=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),@localMonth));
      SET @month_end=DATEADD(HOUR,-7,CONVERT(DATETIME2(0),DATEADD(MONTH,1,@localMonth)));
    END;
    IF NOT EXISTS (SELECT 1 FROM dbo.STUDENT WITH (UPDLOCK,HOLDLOCK) WHERE account_id=@student)
      THROW 51010, 'Student not found.', 1;
    SELECT @currentScore=@monthlyInitial+COALESCE(SUM(e.score_delta),0)
    FROM dbo.REPUTATION_EVENT e
    JOIN dbo.WEEKLY_REPUTATION wr ON wr.weekly_reputation_id=e.weekly_reputation_id
    WHERE wr.student_id=@student AND e.occurred_at>=@month_start AND e.occurred_at<@month_end;
    IF @currentScore<=0 SET @delta=0;
    ELSE IF @delta < -@currentScore SET @delta=-@currentScore;
    DECLARE @week DATE=DATEADD(DAY,-(DATEDIFF(DAY,CONVERT(DATE,'19000101',112),CONVERT(DATE,@at)) % 7),CONVERT(DATE,@at));
    SELECT @weekly=weekly_reputation_id FROM dbo.WEEKLY_REPUTATION WITH (UPDLOCK,HOLDLOCK)
      WHERE student_id=@student AND week_start=@week;
    IF @weekly IS NULL
    BEGIN
      INSERT dbo.WEEKLY_REPUTATION(student_id,week_start,opening_score,current_score,booking_blocked)
      VALUES(@student,@week,@initial,@initial,CASE WHEN @initial<0 THEN 1 ELSE 0 END);
      SET @weekly=CONVERT(BIGINT,SCOPE_IDENTITY());
    END;
    INSERT dbo.REPUTATION_EVENT(weekly_reputation_id,attendance_id,checkout_id,incident_id,
      policy_id,recorded_by_account_id,event_type,score_delta,occurred_at,reason_code,event_notes)
    VALUES(@weekly,CASE WHEN @source_type='ATTENDANCE' THEN @source_id END,
      CASE WHEN @source_type='CHECKOUT' THEN @source_id END,
      CASE WHEN @source_type='ASSET_INCIDENT' THEN @source_id END,
      @policy,@actor_account_id,@event_type,@delta,@at,@reason,@notes);
  COMMIT;
END;

GO
