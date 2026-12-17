/*  */using Microsoft.Data.SqlClient;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Helpers;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Models;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Data;

public sealed class RoomRepository(
    IConfiguration configuration,
    TimeProvider timeProvider,
    AutomaticBookingCancellationService autoCancellation)
{
    private readonly string _connectionString = configuration.GetConnectionString("AccommodationDb")
        ?? throw new InvalidOperationException("Thiếu ConnectionStrings:AccommodationDb.");

    private SqlConnection Connection() => new(_connectionString);

    // CRUD ROOM
    public async Task<List<RoomViewModel>> GetAllRoomsAsync(string? filter = null, string? statusFilter = null)
    {
        await using var connection = Connection();
        await connection.OpenAsync();
        
        var sql = """
            SELECT r.room_id, r.room_code, r.building, r.floor, r.capacity, r.room_status, 
                   r.last_configured_by_admin_id, a.full_name
            FROM dbo.ROOM r
            LEFT JOIN dbo.ACCOUNT a ON a.account_id = r.last_configured_by_admin_id
            WHERE 1=1
            """;
        
        if (!string.IsNullOrWhiteSpace(filter))
            sql += " AND (r.room_code LIKE @filter OR r.building LIKE @filter)";
        if (!string.IsNullOrWhiteSpace(statusFilter))
            sql += " AND r.room_status = @statusFilter";
        
        sql += " ORDER BY r.building, r.floor, r.room_code";
        
        Console.WriteLine($"Filter: '{filter}', StatusFilter: '{statusFilter}'");
        Console.WriteLine($"SQL: {sql}");
        
        await using var command = new SqlCommand(sql, connection);
        if (!string.IsNullOrWhiteSpace(filter))
            command.Parameters.AddWithValue("@filter", $"%{filter}%");
        if (!string.IsNullOrWhiteSpace(statusFilter))
            command.Parameters.AddWithValue("@statusFilter", statusFilter);
        
        var rooms = new List<RoomViewModel>();
        await using var reader = await command.ExecuteReaderAsync();
        while (await reader.ReadAsync())
        {
            rooms.Add(new RoomViewModel
            {
                RoomId = reader.GetInt32(0),           // room_id
                RoomCode = reader.GetString(1),        // room_code
                Building = reader.GetString(2),        // building
                Floor = reader.GetInt16(3),            // floor
                Capacity = reader.GetInt16(4),         // capacity
                RoomStatus = reader.GetString(5),      // room_status
                LastConfiguredByAdminId = reader.IsDBNull(6) ? null : reader.GetInt32(6), // last_configured_by_admin_id
                LastConfiguredByAdminName = reader.IsDBNull(7) ? null : reader.GetString(7) // full_name
            });
        }
        
        Console.WriteLine($"Returned {rooms.Count} rooms");
        return rooms;
    }

    public async Task<RoomViewModel?> GetRoomByIdAsync(int roomId)
    {
        await using var connection = Connection();
        await connection.OpenAsync();
        
        await using var command = new SqlCommand("""
            SELECT r.room_id, r.room_code, r.building, r.floor, r.capacity, r.room_status, 
                   r.last_configured_by_admin_id, a.full_name
            FROM dbo.ROOM r
            LEFT JOIN dbo.ACCOUNT a ON a.account_id = r.last_configured_by_admin_id
            WHERE r.room_id = @roomId
            """, connection);
        command.Parameters.AddWithValue("@roomId", roomId);
        
        await using var reader = await command.ExecuteReaderAsync();
        if (!await reader.ReadAsync()) return null;
        
        return new RoomViewModel
        {
            RoomId = reader.GetInt32(0),           // room_id
            RoomCode = reader.GetString(1),        // room_code
            Building = reader.GetString(2),        // building
            Floor = reader.GetInt16(3),            // floor
            Capacity = reader.GetInt16(4),         // capacity
            RoomStatus = reader.GetString(5),      // room_status
            LastConfiguredByAdminId = reader.IsDBNull(6) ? null : reader.GetInt32(6), // last_configured_by_admin_id
            LastConfiguredByAdminName = reader.IsDBNull(7) ? null : reader.GetString(7) // full_name
        };
    }

    public async Task<int> CreateRoomAsync(RoomViewModel room, int adminAccountId)
    {
        await using var connection = Connection();
        await connection.OpenAsync();
        
        await using var command = new SqlCommand("""
            INSERT INTO dbo.ROOM (room_code, building, floor, capacity, room_status, last_configured_by_admin_id)
            VALUES (@roomCode, @building, @floor, @capacity, @roomStatus, @adminAccountId);
            SELECT CAST(SCOPE_IDENTITY() AS INT);
            """, connection);
        
        command.Parameters.AddWithValue("@roomCode", room.RoomCode.Trim());
        command.Parameters.AddWithValue("@building", room.Building.Trim());
        command.Parameters.AddWithValue("@floor", room.Floor);
        command.Parameters.AddWithValue("@capacity", room.Capacity);
        command.Parameters.AddWithValue("@roomStatus", room.RoomStatus);
        command.Parameters.AddWithValue("@adminAccountId", adminAccountId);
        
        var roomId = await command.ExecuteScalarAsync();
        return (int)roomId!;
    }

    public async Task UpdateRoomAsync(RoomViewModel room, int adminAccountId)
    {
        await using var connection = Connection();
        await connection.OpenAsync();
        
        await using var command = new SqlCommand("""
            UPDATE dbo.ROOM
            SET room_code = @roomCode,
                building = @building,
                floor = @floor,
                capacity = @capacity,
                room_status = @roomStatus,
                last_configured_by_admin_id = @adminAccountId
            WHERE room_id = @roomId
            """, connection);
        
        command.Parameters.AddWithValue("@roomId", room.RoomId);
        command.Parameters.AddWithValue("@roomCode", room.RoomCode.Trim());
        command.Parameters.AddWithValue("@building", room.Building.Trim());
        command.Parameters.AddWithValue("@floor", room.Floor);
        command.Parameters.AddWithValue("@capacity", room.Capacity);
        command.Parameters.AddWithValue("@roomStatus", room.RoomStatus);
        command.Parameters.AddWithValue("@adminAccountId", adminAccountId);
        
        var rowsAffected = await command.ExecuteNonQueryAsync();
        if (rowsAffected == 0) throw new InvalidOperationException("Phòng không tồn tại.");
    }

    public async Task DeleteRoomAsync(int roomId)
    {
        await using var connection = Connection();
        await connection.OpenAsync();
        
        await using var command = new SqlCommand("""
            DELETE FROM dbo.ROOM WHERE room_id = @roomId
            """, connection);
        command.Parameters.AddWithValue("@roomId", roomId);
        
        var rowsAffected = await command.ExecuteNonQueryAsync();
        if (rowsAffected == 0) throw new InvalidOperationException("Phòng không tồn tại.");
    }

    public async Task<List<UsageRoomOption>> GetUsageRoomOptionsAsync()
    {
        var options = new List<UsageRoomOption>();
        await using var connection = Connection();
        await connection.OpenAsync();
        await using var command = new SqlCommand("""
            SELECT room_id, room_code, building, floor
            FROM dbo.ROOM ORDER BY building, floor, room_code
            """, connection);
        await using var reader = await command.ExecuteReaderAsync();
        while (await reader.ReadAsync())
            options.Add(new(reader.GetInt32(0), reader.GetString(1), reader.GetString(2), reader.GetInt16(3)));
        return options;
    }

    // Luôn trả về mọi phòng phù hợp bộ lọc, kể cả khi chưa có lượt sử dụng.
    public async Task<List<RoomUsageSummary>> GetUsageStatisticsAsync(
        DateTime startDate, DateTime endDate, string? building, short? floor, int? roomId)
    {
        await using var connection = Connection();
        await connection.OpenAsync();

        await using var command = new SqlCommand("""
            SELECT
                r.room_id,
                r.room_code,
                r.building,
                r.floor,
                COUNT(b.booking_id) AS booking_count,
                CONVERT(decimal(12,1), COALESCE(SUM(DATEDIFF_BIG(MINUTE,
                    CASE WHEN b.start_at < @startDate THEN @startDate ELSE b.start_at END,
                    CASE WHEN b.end_at > @endDate THEN @endDate ELSE b.end_at END)), 0) / 60.0) AS total_hours
            FROM dbo.ROOM r
            LEFT JOIN dbo.BOOKING b ON b.room_id = r.room_id
              AND b.start_at < @endDate AND b.end_at > @startDate
              AND b.booking_status NOT IN ('CANCELLED', 'REJECTED')
            WHERE (@building IS NULL OR r.building = @building)
              AND (@floor IS NULL OR r.floor = @floor)
              AND (@roomId IS NULL OR r.room_id = @roomId)
            GROUP BY r.room_id, r.room_code, r.building, r.floor
            ORDER BY r.building, r.floor, r.room_code
            """, connection);
        command.Parameters.AddWithValue("@startDate", startDate);
        command.Parameters.AddWithValue("@endDate", endDate);
        command.Parameters.Add("@building", System.Data.SqlDbType.NVarChar, 100).Value = (object?)building ?? DBNull.Value;
        command.Parameters.Add("@floor", System.Data.SqlDbType.SmallInt).Value = (object?)floor ?? DBNull.Value;
        command.Parameters.Add("@roomId", System.Data.SqlDbType.Int).Value = (object?)roomId ?? DBNull.Value;

        var statistics = new List<RoomUsageSummary>();
        await using var reader = await command.ExecuteReaderAsync();
        while (await reader.ReadAsync())
        {
            statistics.Add(new RoomUsageSummary
            {
                RoomId = reader.GetInt32(0),
                RoomNumber = reader.GetString(1),
                Building = reader.GetString(2),
                Floor = reader.GetInt16(3),
                BookingCount = reader.GetInt32(4),
                TotalHours = reader.GetDecimal(5)
            });
        }
        return statistics;
    }

    // Lấy danh sách asset incident chờ duyệt
    public async Task<List<dynamic>> GetPendingIncidentsAsync()
    {
        var now = timeProvider.GetUtcNow().UtcDateTime;
        var offsetMinutes = (int)TimeZoneInfo.Local.GetUtcOffset(SystemTime.AsUtc(now)).TotalMinutes;

        await using var connection = Connection();
        await connection.OpenAsync();
        
        await using var command = new SqlCommand("""
            SELECT 
                ai.incident_id AS IncidentId,
                r.room_code AS RoomNumber,
                acc.full_name AS StudentName,
                ra.asset_name AS AssetType,
                ai.incident_notes AS Description,
                ai.reported_at AS ReportedAt,
                ai.review_status AS ReviewStatus,
                ai.incident_type AS Severity,
                CASE
                    WHEN penalty.event_id IS NOT NULL THEN ABS(penalty.score_delta)
                    WHEN ai.review_status = 'PENDING' AND ai.fault_source = 'STUDENT'
                        THEN CASE
                            WHEN incident_policy.monthly_initial_score + incident_score.delta > 0
                                THEN incident_policy.monthly_initial_score + incident_score.delta
                            ELSE 0
                        END
                    ELSE 0
                END AS PointsDeducted,
                CASE WHEN penalty.event_id IS NULL THEN CAST(0 AS bit) ELSE CAST(1 AS bit) END AS PenaltyApplied,
                ai.fault_source AS FaultSource
            FROM dbo.ASSET_INCIDENT ai
            INNER JOIN dbo.INSPECTION_ITEM ii ON ii.inspection_item_id = ai.inspection_item_id
            INNER JOIN dbo.INSPECTION i ON i.inspection_id = ii.inspection_id
            INNER JOIN dbo.BOOKING b ON b.booking_id = i.booking_id
            INNER JOIN dbo.ROOM r ON r.room_id = b.room_id
            INNER JOIN dbo.ROOM_ASSET ra ON ra.asset_id = ii.asset_id
            INNER JOIN dbo.STUDENT s ON s.account_id = b.student_id
            INNER JOIN dbo.ACCOUNT acc ON acc.account_id = s.account_id
            LEFT JOIN dbo.REPUTATION_EVENT penalty ON penalty.incident_id = ai.incident_id
            OUTER APPLY (
                SELECT DATEFROMPARTS(
                    YEAR(DATEADD(MINUTE, @offsetMinutes, ai.reported_at)),
                    MONTH(DATEADD(MINUTE, @offsetMinutes, ai.reported_at)), 1) AS month_start_local
            ) incident_date
            OUTER APPLY (
                SELECT DATEADD(MINUTE, -@offsetMinutes, CONVERT(datetime2(0), incident_date.month_start_local)) AS month_start_utc
            ) incident_month
            OUTER APPLY (
                SELECT TOP (1) p.policy_id, p.monthly_initial_score
                FROM dbo.POLICY p
                WHERE p.effective_from <= ai.reported_at
                  AND (p.effective_to IS NULL OR p.effective_to > ai.reported_at)
                ORDER BY p.effective_from DESC, p.policy_id DESC
            ) incident_policy
            OUTER APPLY (
                SELECT COALESCE(SUM(e.score_delta), 0) AS delta
                FROM dbo.REPUTATION_EVENT e
                INNER JOIN dbo.WEEKLY_REPUTATION wr
                    ON wr.weekly_reputation_id = e.weekly_reputation_id
                WHERE wr.student_id = s.account_id
                  AND e.occurred_at >= incident_month.month_start_utc
                  AND e.occurred_at < DATEADD(MONTH, 1, incident_month.month_start_utc)
            ) incident_score
            ORDER BY ai.reported_at DESC
            """, connection);
        command.Parameters.AddWithValue("@now", now);
        command.Parameters.AddWithValue("@offsetMinutes", offsetMinutes);
        
        var incidents = new List<dynamic>();
        await using var reader = await command.ExecuteReaderAsync();
        while (await reader.ReadAsync())
        {
            incidents.Add(new
            {
                IncidentId = reader.GetInt64(0),
                RoomNumber = reader.GetString(1),
                StudentName = reader.GetString(2),
                AssetType = reader.GetString(3),
                Description = reader.IsDBNull(4) ? "" : reader.GetString(4),
                ReportedAt = reader.GetDateTime(5),
                ReviewStatus = reader.GetString(6),
                Severity = reader.GetString(7),
                PointsDeducted = reader.GetInt32(8),
                PenaltyApplied = reader.GetBoolean(9),
                FaultSource = reader.GetString(10)
            });
        }
        return incidents;
    }

    public async Task<dynamic?> GetIncidentByIdAsync(long incidentId)
    {
        var now = timeProvider.GetUtcNow().UtcDateTime;
        var localToday = DateOnly.FromDateTime(timeProvider.GetLocalNow().DateTime);
        var monthStartLocal = new DateOnly(localToday.Year, localToday.Month, 1);
        var monthStart = SystemTime.LocalDayStartUtc(monthStartLocal);
        var monthEnd = SystemTime.LocalDayStartUtc(monthStartLocal.AddMonths(1));

        await using var connection = Connection();
        await connection.OpenAsync();

        DateTime incidentAt;
        await using (var lookup = new SqlCommand(
            "SELECT reported_at FROM dbo.ASSET_INCIDENT WHERE incident_id = @incidentId", connection))
        {
            lookup.Parameters.AddWithValue("@incidentId", incidentId);
            if (await lookup.ExecuteScalarAsync() is not DateTime reportedAt) return null;
            incidentAt = reportedAt;
        }
        var incidentDay = DateOnly.FromDateTime(SystemTime.ToMachineLocal(incidentAt));
        var incidentMonthLocal = new DateOnly(incidentDay.Year, incidentDay.Month, 1);
        var incidentMonthStart = SystemTime.LocalDayStartUtc(incidentMonthLocal);
        var incidentMonthEnd = SystemTime.LocalDayStartUtc(incidentMonthLocal.AddMonths(1));
        
        await using var command = new SqlCommand("""
            SELECT 
                ai.incident_id AS IncidentId,
                r.room_code AS RoomNumber,
                acc.full_name AS StudentName,
                ai.reported_at AS ReportedAt,
                ra.asset_name AS AssetType,
                ai.incident_type AS Severity,
                ai.incident_notes AS Description,
                ai.review_status AS ReviewStatus,
                ai.reviewed_by_admin_id AS ReviewedByAdminId,
                ai.reviewed_at AS ReviewedAt,
                CASE
                    WHEN policy.policy_id IS NULL THEN NULL
                    WHEN EXISTS (
                        SELECT 1 FROM dbo.ASSET_INCIDENT unpaid
                        JOIN dbo.INSPECTION_ITEM ui ON ui.inspection_item_id = unpaid.inspection_item_id
                        JOIN dbo.INSPECTION uins ON uins.inspection_id = ui.inspection_id
                        JOIN dbo.BOOKING ub ON ub.booking_id = uins.booking_id
                        WHERE ub.student_id = s.account_id
                          AND unpaid.fault_source = 'STUDENT'
                          AND unpaid.review_status = 'CONFIRMED'
                          AND unpaid.payos_verified_at IS NULL
                    ) THEN 0
                    ELSE CASE WHEN policy.monthly_initial_score + monthly_score.delta > 0
                        THEN policy.monthly_initial_score + monthly_score.delta ELSE 0 END
                END AS CurrentReputationScore,
                CASE
                    WHEN penalty.event_id IS NOT NULL THEN ABS(penalty.score_delta)
                    WHEN ai.review_status = 'PENDING' AND ai.fault_source = 'STUDENT'
                        THEN CASE
                            WHEN incident_policy.monthly_initial_score + incident_score.delta > 0
                                THEN incident_policy.monthly_initial_score + incident_score.delta
                            ELSE 0
                        END
                    ELSE 0
                END AS PointsDeducted,
                CASE WHEN penalty.event_id IS NULL THEN CAST(0 AS bit) ELSE CAST(1 AS bit) END AS PenaltyApplied,
                ai.incident_notes AS AdminNotes,
                b.booking_id AS BookingId,
                ai.fault_source AS FaultSource
            FROM dbo.ASSET_INCIDENT ai
            INNER JOIN dbo.INSPECTION_ITEM ii ON ii.inspection_item_id = ai.inspection_item_id
            INNER JOIN dbo.INSPECTION i ON i.inspection_id = ii.inspection_id
            INNER JOIN dbo.BOOKING b ON b.booking_id = i.booking_id
            INNER JOIN dbo.ROOM r ON r.room_id = b.room_id
            INNER JOIN dbo.ROOM_ASSET ra ON ra.asset_id = ii.asset_id
            INNER JOIN dbo.STUDENT s ON s.account_id = b.student_id
            INNER JOIN dbo.ACCOUNT acc ON acc.account_id = s.account_id
            LEFT JOIN dbo.REPUTATION_EVENT penalty ON penalty.incident_id = ai.incident_id
            OUTER APPLY (
                SELECT TOP (1) p.policy_id, p.monthly_initial_score
                FROM dbo.POLICY p
                WHERE p.effective_from <= @now
                  AND (p.effective_to IS NULL OR p.effective_to > @now)
                ORDER BY p.effective_from DESC, p.policy_id DESC
            ) policy
            OUTER APPLY (
                SELECT COALESCE(SUM(e.score_delta), 0) AS delta
                FROM dbo.REPUTATION_EVENT e
                INNER JOIN dbo.WEEKLY_REPUTATION wr
                    ON wr.weekly_reputation_id = e.weekly_reputation_id
                WHERE wr.student_id = s.account_id
                  AND e.occurred_at >= @monthStart
                  AND e.occurred_at < @monthEnd
            ) monthly_score
            OUTER APPLY (
                SELECT TOP (1) p.monthly_initial_score
                FROM dbo.POLICY p
                WHERE p.effective_from <= @incidentAt
                  AND (p.effective_to IS NULL OR p.effective_to > @incidentAt)
                ORDER BY p.effective_from DESC, p.policy_id DESC
            ) incident_policy
            OUTER APPLY (
                SELECT COALESCE(SUM(e.score_delta), 0) AS delta
                FROM dbo.REPUTATION_EVENT e
                JOIN dbo.WEEKLY_REPUTATION wr ON wr.weekly_reputation_id = e.weekly_reputation_id
                WHERE wr.student_id = s.account_id
                  AND e.occurred_at >= @incidentMonthStart
                  AND e.occurred_at < @incidentMonthEnd
            ) incident_score
            WHERE ai.incident_id = @incidentId
            """, connection);
        command.Parameters.AddWithValue("@incidentId", incidentId);
        command.Parameters.AddWithValue("@now", now);
        command.Parameters.AddWithValue("@monthStart", monthStart);
        command.Parameters.AddWithValue("@monthEnd", monthEnd);
        command.Parameters.AddWithValue("@incidentAt", incidentAt);
        command.Parameters.AddWithValue("@incidentMonthStart", incidentMonthStart);
        command.Parameters.AddWithValue("@incidentMonthEnd", incidentMonthEnd);
        
        await using var reader = await command.ExecuteReaderAsync();
        if (!await reader.ReadAsync()) return null;
        
        return new
        {
            IncidentId = reader.GetInt64(0),
            RoomNumber = reader.GetString(1),
            StudentName = reader.GetString(2),
            ReportedAt = reader.GetDateTime(3),
            AssetType = reader.GetString(4),
            Severity = reader.GetString(5),
            Description = reader.IsDBNull(6) ? "" : reader.GetString(6),
            ReviewStatus = reader.GetString(7),
            ReviewedByAdminId = reader.IsDBNull(8) ? (int?)null : reader.GetInt32(8),
            ReviewedAt = reader.IsDBNull(9) ? (DateTime?)null : reader.GetDateTime(9),
            CurrentReputationScore = reader.IsDBNull(10) ? (int?)null : reader.GetInt32(10),
            PointsDeducted = reader.GetInt32(11),
            PenaltyApplied = reader.GetBoolean(12),
            AdminNotes = reader.IsDBNull(13) ? "" : reader.GetString(13),
            BookingId = reader.GetInt64(14),
            FaultSource = reader.GetString(15)
        };
    }

    public async Task ReviewIncidentAsync(long incidentId, int adminAccountId, bool verifiedMissing, string? notes)
    {
        await using var connection = Connection();
        await connection.OpenAsync();
        
        await using var command = new SqlCommand("""
            UPDATE dbo.ASSET_INCIDENT
            SET review_status = @reviewStatus,
                verified_missing = @verifiedMissing,
                reviewed_by_admin_id = @adminAccountId,
                reviewed_at = @now,
                incident_notes = @notes
            WHERE incident_id = @incidentId
            """, connection);
        
        command.Parameters.AddWithValue("@incidentId", incidentId);
        command.Parameters.AddWithValue("@reviewStatus", verifiedMissing ? "APPROVED" : "REJECTED");
        command.Parameters.AddWithValue("@verifiedMissing", verifiedMissing);
        command.Parameters.AddWithValue("@adminAccountId", adminAccountId);
        command.Parameters.AddWithValue("@now", timeProvider.GetUtcNow().UtcDateTime);
        command.Parameters.AddWithValue("@notes", (object?)notes ?? DBNull.Value);
        
        var rowsAffected = await command.ExecuteNonQueryAsync();
        if (rowsAffected == 0) throw new InvalidOperationException("Sự cố không tồn tại.");
    }

    public async Task<int> ReviewIncidentAndApplyPenaltyAsync(
        long incidentId,
        string decision,
        int adminAccountId,
        string? adminNotes)
    {
        var now = timeProvider.GetUtcNow().UtcDateTime;
        await using var connection = Connection();
        await connection.OpenAsync();

        DateTime incidentAt;
        await using (var incidentCommand = new SqlCommand(
            "SELECT reported_at FROM dbo.ASSET_INCIDENT WHERE incident_id = @incidentId", connection))
        {
            incidentCommand.Parameters.AddWithValue("@incidentId", incidentId);
            var value = await incidentCommand.ExecuteScalarAsync();
            if (value is not DateTime reportedAt)
                throw new InvalidOperationException("Sự cố không tồn tại.");
            incidentAt = reportedAt;
        }

        var incidentLocalDay = DateOnly.FromDateTime(SystemTime.ToMachineLocal(incidentAt));
        var monthStartLocal = new DateOnly(incidentLocalDay.Year, incidentLocalDay.Month, 1);
        var monthStart = SystemTime.LocalDayStartUtc(monthStartLocal);
        var monthEnd = SystemTime.LocalDayStartUtc(monthStartLocal.AddMonths(1));
        var daysSinceMonday = ((int)incidentLocalDay.DayOfWeek + 6) % 7;
        var weekStart = incidentLocalDay.AddDays(-daysSinceMonday).ToDateTime(TimeOnly.MinValue);

        await using var command = new SqlCommand("""
            SET XACT_ABORT ON;
            BEGIN TRANSACTION;

            DECLARE @studentId int;
            DECLARE @assetId bigint;
            DECLARE @incidentType varchar(30);
            DECLARE @faultSource varchar(20);
            DECLARE @currentStatus varchar(20);

            SELECT
                @studentId = b.student_id,
                @assetId = ii.asset_id,
                @incidentType = ai.incident_type,
                @faultSource = ai.fault_source,
                @currentStatus = ai.review_status
            FROM dbo.ASSET_INCIDENT ai WITH (UPDLOCK, HOLDLOCK)
            INNER JOIN dbo.INSPECTION_ITEM ii ON ii.inspection_item_id = ai.inspection_item_id
            INNER JOIN dbo.INSPECTION i ON i.inspection_id = ii.inspection_id
            INNER JOIN dbo.BOOKING b ON b.booking_id = i.booking_id
            WHERE ai.incident_id = @incidentId;

            IF @studentId IS NULL
                THROW 51101, 'Asset incident was not found.', 1;
            IF @currentStatus <> 'PENDING'
                THROW 51102, 'Asset incident has already been reviewed.', 1;

            UPDATE dbo.ASSET_INCIDENT
            SET review_status = @decision,
                reviewed_by_admin_id = @adminAccountId,
                reviewed_at = @now,
                incident_notes = @notes,
                verified_missing = CASE 
                    WHEN @decision = 'CONFIRMED' AND incident_type = 'MISSING' THEN 1 
                    ELSE 0 
                END
            WHERE incident_id = @incidentId
              AND review_status = 'PENDING';

            IF @decision = 'CONFIRMED'
                UPDATE dbo.ROOM_ASSET
                SET asset_status = 'MAINTENANCE'
                WHERE asset_id = @assetId
                  AND asset_status <> 'RETIRED'
                  AND deleted_at IS NULL;

            DECLARE @deductedPoints int = 0;

            IF @decision = 'CONFIRMED' AND @faultSource = 'STUDENT'
            BEGIN
                DECLARE @policyId int;
                DECLARE @monthlyInitialScore int;
                DECLARE @weeklyInitialScore int;
                DECLARE @currentScore int;
                DECLARE @weeklyReputationId bigint;

                SELECT TOP (1)
                    @policyId = p.policy_id,
                    @monthlyInitialScore = p.monthly_initial_score,
                    @weeklyInitialScore = p.weekly_initial_score
                FROM dbo.POLICY p
                WHERE p.effective_from <= @incidentAt
                  AND (p.effective_to IS NULL OR p.effective_to > @incidentAt)
                ORDER BY p.effective_from DESC, p.policy_id DESC;

                IF @policyId IS NULL
                    THROW 51016, 'No policy effective at the review time.', 1;

                -- Serialize every penalty for this student before reading the monthly balance.
                DECLARE @lockedStudentId int;
                SELECT @lockedStudentId = account_id
                FROM dbo.STUDENT WITH (UPDLOCK, HOLDLOCK)
                WHERE account_id = @studentId;

                SELECT @currentScore = @monthlyInitialScore + COALESCE(SUM(e.score_delta), 0)
                FROM dbo.REPUTATION_EVENT e
                INNER JOIN dbo.WEEKLY_REPUTATION wr
                    ON wr.weekly_reputation_id = e.weekly_reputation_id
                WHERE wr.student_id = @studentId
                  AND e.occurred_at >= @monthStart
                  AND e.occurred_at < @monthEnd;

                SET @deductedPoints = CASE WHEN @currentScore > 0 THEN @currentScore ELSE 0 END;

                IF EXISTS (SELECT 1 FROM dbo.REPUTATION_EVENT WHERE incident_id = @incidentId)
                    THROW 51011, 'Penalty for this incident already exists.', 1;

                SELECT @weeklyReputationId = weekly_reputation_id
                FROM dbo.WEEKLY_REPUTATION WITH (UPDLOCK, HOLDLOCK)
                WHERE student_id = @studentId AND week_start = @weekStart;

                IF @weeklyReputationId IS NULL
                BEGIN
                    INSERT dbo.WEEKLY_REPUTATION
                        (student_id, week_start, opening_score, current_score, booking_blocked, updated_at)
                    VALUES
                        (@studentId, @weekStart, @weeklyInitialScore,
                         CASE WHEN @currentScore - @deductedPoints > 0 THEN @currentScore - @deductedPoints ELSE 0 END,
                         0,
                         @now);
                    SET @weeklyReputationId = CONVERT(bigint, SCOPE_IDENTITY());
                END
                ELSE
                BEGIN
                    UPDATE dbo.WEEKLY_REPUTATION
                    SET current_score = CASE WHEN @currentScore - @deductedPoints > 0 THEN @currentScore - @deductedPoints ELSE 0 END,
                        booking_blocked = 0,
                        updated_at = @now
                    WHERE weekly_reputation_id = @weeklyReputationId;
                END;

                INSERT dbo.REPUTATION_EVENT
                    (weekly_reputation_id, attendance_id, checkout_id, incident_id,
                     policy_id, recorded_by_account_id, event_type, score_delta,
                     occurred_at, reason_code, event_notes)
                VALUES
                    (@weeklyReputationId, NULL, NULL, @incidentId,
                     @policyId, @adminAccountId,
                     CASE WHEN @incidentType = 'MISSING' THEN 'MISSING_ASSET' ELSE 'DAMAGED_ASSET' END,
                     -@deductedPoints, @incidentAt,
                     CASE WHEN @incidentType = 'MISSING' THEN 'MISSING_ITEM' ELSE 'DAMAGED_ITEM' END,
                     @notes);
            END;

            COMMIT TRANSACTION;
            SELECT @deductedPoints;
            """, connection);

        command.Parameters.AddWithValue("@incidentId", incidentId);
        command.Parameters.AddWithValue("@decision", decision);
        command.Parameters.AddWithValue("@adminAccountId", adminAccountId);
        command.Parameters.AddWithValue("@now", now);
        command.Parameters.AddWithValue("@incidentAt", incidentAt);
        command.Parameters.AddWithValue("@monthStart", monthStart);
        command.Parameters.AddWithValue("@monthEnd", monthEnd);
        command.Parameters.AddWithValue("@weekStart", weekStart);
        command.Parameters.AddWithValue("@notes", (object?)adminNotes ?? DBNull.Value);

        var deductedPoints = Convert.ToInt32(await command.ExecuteScalarAsync());
        if (decision == "CONFIRMED") await autoCancellation.CancelSafelyAsync();
        return deductedPoints;
    }

    public async Task<List<BookingUsageDetail>> GetUsageDetailsAsync(
        DateTime startDate,
        DateTime endDate,
        int roomId)
    {
        var now = timeProvider.GetUtcNow().UtcDateTime;
        var localToday = DateOnly.FromDateTime(timeProvider.GetLocalNow().DateTime);
        var monthStartLocal = new DateOnly(localToday.Year, localToday.Month, 1);
        var monthStart = SystemTime.LocalDayStartUtc(monthStartLocal);
        var monthEnd = SystemTime.LocalDayStartUtc(monthStartLocal.AddMonths(1));

        await using var connection = Connection();
        await connection.OpenAsync();

        var sql = """
            SELECT
                b.booking_id,
                s.account_id,
                s.student_code,
                a.full_name,
                a.email,
                s.cohort,
                s.enrollment_status,
                r.room_id,
                r.room_code,
                r.building,
                r.floor,
                b.start_at,
                b.end_at,
                b.booking_status,
                b.purpose,
                CASE
                    WHEN policy.policy_id IS NULL THEN NULL
                    WHEN unpaid.has_unpaid = 1 THEN 0
                    ELSE CASE WHEN policy.monthly_initial_score + reputation.monthly_delta > 0
                        THEN policy.monthly_initial_score + reputation.monthly_delta ELSE 0 END
                END AS current_reputation_score,
                CASE
                    WHEN policy.policy_id IS NULL THEN NULL
                    WHEN (CASE WHEN unpaid.has_unpaid = 1 THEN 0 ELSE policy.monthly_initial_score + reputation.monthly_delta END) < policy.booking_block_below
                        THEN CAST(1 AS bit)
                    ELSE CAST(0 AS bit)
                END AS booking_blocked,
                att.actual_checkin_at,
                co.actual_checkout_at,
                CASE
                    WHEN co.checkout_id IS NOT NULL THEN 'USED'
                    WHEN att.actual_checkin_at IS NOT NULL THEN 'IN_USE'
                    ELSE 'NOT_USED'
                END AS usage_status
            FROM dbo.BOOKING b
            INNER JOIN dbo.ROOM r ON r.room_id = b.room_id
            INNER JOIN dbo.STUDENT s ON s.account_id = b.student_id
            INNER JOIN dbo.ACCOUNT a ON a.account_id = s.account_id
            LEFT JOIN dbo.ATTENDANCE att ON att.booking_id = b.booking_id
            LEFT JOIN dbo.CHECKOUT co ON co.booking_id = b.booking_id
            OUTER APPLY (
                SELECT TOP (1)
                    p.policy_id,
                    p.monthly_initial_score,
                    p.booking_block_below
                FROM dbo.POLICY p
                WHERE p.effective_from <= @now
                  AND (p.effective_to IS NULL OR p.effective_to > @now)
                ORDER BY p.effective_from DESC, p.policy_id DESC
            ) policy
            OUTER APPLY (
                SELECT COALESCE(SUM(e.score_delta), 0) AS monthly_delta
                FROM dbo.REPUTATION_EVENT e
                INNER JOIN dbo.WEEKLY_REPUTATION wr
                    ON wr.weekly_reputation_id = e.weekly_reputation_id
                WHERE wr.student_id = s.account_id
                  AND e.occurred_at >= @monthStart
                  AND e.occurred_at < @monthEnd
            ) reputation
            OUTER APPLY (
                SELECT CASE WHEN EXISTS (
                    SELECT 1 FROM dbo.ASSET_INCIDENT ai
                    JOIN dbo.INSPECTION_ITEM ii ON ii.inspection_item_id = ai.inspection_item_id
                    JOIN dbo.INSPECTION ins ON ins.inspection_id = ii.inspection_id
                    JOIN dbo.BOOKING ub ON ub.booking_id = ins.booking_id
                    WHERE ub.student_id = s.account_id
                      AND ai.fault_source = 'STUDENT'
                      AND ai.review_status = 'CONFIRMED'
                      AND ai.payos_verified_at IS NULL
                ) THEN 1 ELSE 0 END AS has_unpaid
            ) unpaid
            WHERE b.start_at < @endDate AND b.end_at > @startDate
              AND b.booking_status NOT IN ('CANCELLED', 'REJECTED')
              AND r.room_id = @roomId
            """;

        sql += " ORDER BY b.start_at DESC, b.booking_id DESC";

        await using var command = new SqlCommand(sql, connection);
        command.Parameters.AddWithValue("@startDate", startDate);
        command.Parameters.AddWithValue("@endDate", endDate);
        command.Parameters.AddWithValue("@now", now);
        command.Parameters.AddWithValue("@monthStart", monthStart);
        command.Parameters.AddWithValue("@monthEnd", monthEnd);
        command.Parameters.AddWithValue("@roomId", roomId);

        var details = new List<BookingUsageDetail>();
        await using var reader = await command.ExecuteReaderAsync();
        while (await reader.ReadAsync())
        {
            details.Add(new BookingUsageDetail
            {
                BookingId = reader.GetInt64(0),
                StudentId = reader.GetInt32(1),
                StudentCode = reader.GetString(2),
                StudentName = TextHelper.FixEncoding(reader.GetString(3)),
                Email = reader.GetString(4),
                Cohort = reader.IsDBNull(5) ? null : reader.GetString(5),
                EnrollmentStatus = reader.GetString(6),
                RoomId = reader.GetInt32(7),
                RoomCode = reader.GetString(8),
                Building = reader.GetString(9),
                Floor = reader.GetInt16(10),
                StartAt = SystemTime.AsUtc(reader.GetDateTime(11)),
                EndAt = SystemTime.AsUtc(reader.GetDateTime(12)),
                BookingStatus = reader.GetString(13),
                Purpose = reader.IsDBNull(14) ? null : reader.GetString(14),
                ReputationScore = reader.IsDBNull(15) ? null : reader.GetInt32(15),
                BookingBlocked = reader.IsDBNull(16) ? null : reader.GetBoolean(16),
                ActualCheckInAt = reader.IsDBNull(17) ? null : SystemTime.AsUtc(reader.GetDateTime(17)),
                ActualCheckOutAt = reader.IsDBNull(18) ? null : SystemTime.AsUtc(reader.GetDateTime(18)),
                UsageStatus = reader.GetString(19)
            });
        }

        return details;
    }
}
