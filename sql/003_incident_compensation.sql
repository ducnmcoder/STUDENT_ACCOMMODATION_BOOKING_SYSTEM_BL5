-- Run after 002_student_booking_rules.sql on an existing installation.
USE [StudentAccommodationBookingDB];
GO

-- Existing incidents have no recorded cause. Preserve the old penalty cases as
-- student-caused; all other historical reports default to system-caused.
IF COL_LENGTH('dbo.ASSET_INCIDENT', 'fault_source') IS NULL
    ALTER TABLE dbo.ASSET_INCIDENT ADD fault_source VARCHAR(20) NOT NULL
        CONSTRAINT DF_ASSET_INCIDENT_fault_source DEFAULT ('SYSTEM');
GO
IF COL_LENGTH('dbo.ASSET_INCIDENT', 'compensation_amount') IS NULL
    ALTER TABLE dbo.ASSET_INCIDENT ADD compensation_amount DECIMAL(18,2) NULL;
GO
IF COL_LENGTH('dbo.ASSET_INCIDENT', 'compensation_paid_at') IS NULL
    ALTER TABLE dbo.ASSET_INCIDENT ADD compensation_paid_at DATETIME2(0) NULL;
GO

UPDATE ai SET fault_source = 'STUDENT'
FROM dbo.ASSET_INCIDENT ai
WHERE ai.fault_source = 'SYSTEM'
  AND EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT e WHERE e.incident_id = ai.incident_id);
GO

IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.ASSET_INCIDENT') AND name = 'CK_ASSET_INCIDENT_fault_source')
    ALTER TABLE dbo.ASSET_INCIDENT ADD CONSTRAINT CK_ASSET_INCIDENT_fault_source
        CHECK (fault_source IN ('STUDENT', 'SYSTEM'));
GO
IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.ASSET_INCIDENT') AND name = 'CK_ASSET_INCIDENT_compensation')
    ALTER TABLE dbo.ASSET_INCIDENT ADD CONSTRAINT CK_ASSET_INCIDENT_compensation
        CHECK ((compensation_amount IS NULL OR (fault_source = 'STUDENT' AND review_status = 'CONFIRMED' AND compensation_amount > 0))
           AND (compensation_paid_at IS NULL OR compensation_amount IS NOT NULL));
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID('dbo.ASSET_INCIDENT') AND name = 'IX_ASSET_INCIDENT_unpaid_student')
    CREATE INDEX IX_ASSET_INCIDENT_unpaid_student
        ON dbo.ASSET_INCIDENT (fault_source, review_status, compensation_paid_at, inspection_item_id)
        INCLUDE (compensation_amount, reported_at);
GO

-- DAMAGED now uses the same full-month penalty as MISSING.
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.REPUTATION_EVENT') AND name = 'CK_REPUTATION_EVENT_source')
    ALTER TABLE dbo.REPUTATION_EVENT DROP CONSTRAINT CK_REPUTATION_EVENT_source;
GO
ALTER TABLE dbo.REPUTATION_EVENT ADD CONSTRAINT CK_REPUTATION_EVENT_source CHECK
    (((event_type = 'NO_SHOW' OR event_type = 'LATE_CHECKIN') AND attendance_id IS NOT NULL AND checkout_id IS NULL AND incident_id IS NULL)
      OR (event_type = 'LATE_CHECKOUT' AND attendance_id IS NULL AND checkout_id IS NOT NULL AND incident_id IS NULL)
      OR (event_type IN ('MISSING_ASSET', 'DAMAGED_ASSET') AND attendance_id IS NULL AND checkout_id IS NULL AND incident_id IS NOT NULL)
      OR (event_type = 'MANUAL_ADJUSTMENT' AND attendance_id IS NULL AND checkout_id IS NULL AND incident_id IS NULL AND recorded_by_account_id IS NOT NULL));
GO
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id = OBJECT_ID('dbo.REPUTATION_EVENT') AND name = 'CK_REPUTATION_EVENT_type')
    ALTER TABLE dbo.REPUTATION_EVENT DROP CONSTRAINT CK_REPUTATION_EVENT_type;
GO
ALTER TABLE dbo.REPUTATION_EVENT ADD CONSTRAINT CK_REPUTATION_EVENT_type
    CHECK (event_type IN ('MANUAL_ADJUSTMENT', 'MISSING_ASSET', 'DAMAGED_ASSET', 'LATE_CHECKOUT', 'NO_SHOW', 'LATE_CHECKIN'));
GO
