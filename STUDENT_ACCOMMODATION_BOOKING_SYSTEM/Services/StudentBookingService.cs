using System.Data;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Data;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Helpers;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Models;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Services;

public sealed class StudentBookingService(
    BookingDbContext db,
    StudentCompensationRepository compensation,
    IConfiguration configuration,
    TimeProvider timeProvider)
{
    private readonly string _connectionString = configuration.GetConnectionString("AccommodationDb")
        ?? throw new InvalidOperationException("Thiếu ConnectionStrings:AccommodationDb.");

    public async Task<IReadOnlyList<RoomItem>> GetRoomsAsync()
    {
        var rooms = await db.Rooms.AsNoTracking().OrderBy(r => r.Building).ThenBy(r => r.Floor)
            .ThenBy(r => r.Code).ToListAsync();
        return await WithAssetsAsync(rooms);
    }

    public async Task<IReadOnlyList<AvailableRoom>> GetAvailableRoomsAsync(AvailabilityQuery filter)
    {
        var query = db.Rooms.AsNoTracking().Where(r => r.Status == "AVAILABLE");
        if (!string.IsNullOrWhiteSpace(filter.Building)) query = query.Where(r => r.Building == filter.Building);
        if (filter.Floor.HasValue) query = query.Where(r => r.Floor == filter.Floor.Value);
        if (filter.Capacity.HasValue) query = query.Where(r => r.Capacity >= filter.Capacity.Value);
        var rooms = await query.OrderBy(r => r.Building).ThenBy(r => r.Floor).ThenBy(r => r.Code).ToListAsync();
        var roomItems = await WithAssetsAsync(rooms);
        var ids = rooms.Select(r => r.Id).ToArray();
        if (ids.Length == 0) return [];

        var dayStart = SystemTime.LocalDayStartUtc(filter.Date!.Value);
        var dayEnd = dayStart.AddDays(1);
        var now = timeProvider.GetUtcNow().UtcDateTime;
        var occupied = await db.Bookings.AsNoTracking()
            .Where(b => ids.Contains(b.RoomId) &&
                (b.Status == "PENDING" || b.Status == "APPROVED" || b.Status == "COMPLETED") &&
                b.StartAt < dayEnd && dayStart < b.EndAt)
            .OrderBy(b => b.StartAt).Select(b => new { b.RoomId, b.StartAt, b.EndAt }).ToListAsync();
        var byRoom = occupied.GroupBy(b => b.RoomId).ToDictionary(g => g.Key, g => g.ToArray());
        var result = new List<AvailableRoom>();
        foreach (var room in roomItems)
        {
            var slots = new List<AvailableSlot>();
            byRoom.TryGetValue(room.Id, out var reservations);
            foreach (var hour in BookingSlots.StartHours)
            {
                var (slotStart, slotEnd) = BookingSlots.OnDate(filter.Date.Value, hour);
                var tooLate = !BookingSlots.HasEnoughTime(slotEnd, now);
                var isBooked = reservations?.Any(r => r.StartAt < slotEnd && slotStart < r.EndAt) == true;
                slots.Add(new AvailableSlot(slotStart, slotEnd, !tooLate && !isBooked,
                    tooLate ? slotEnd <= now ? "PAST" : "TOO_LATE" : isBooked ? "BOOKED" : null));
            }
            result.Add(new AvailableRoom(room, slots));
        }
        return result;
    }

    private async Task<IReadOnlyList<RoomItem>> WithAssetsAsync(List<StudentRoomRecord> rooms)
    {
        var ids = rooms.Select(r => r.Id).ToArray();
        if (ids.Length == 0) return [];
        var assets = await db.RoomAssets.AsNoTracking()
            .Where(a => ids.Contains(a.RoomId) && a.Status == "ACTIVE" && a.DeletedAt == null)
            .OrderBy(a => a.Name).Select(a => new { a.RoomId, a.Name }).ToListAsync();
        var assetNames = assets.GroupBy(a => a.RoomId)
            .ToDictionary(g => g.Key, g => (IReadOnlyList<string>)g.Select(a => a.Name).ToArray());
        return rooms.Select(r => new RoomItem(r.Id, r.Code, r.Building, r.Floor,
            r.Capacity, r.Status, assetNames.GetValueOrDefault(r.Id) ?? [])).ToArray();
    }

    public Task<List<string>> GetBuildingsAsync() => db.Rooms.AsNoTracking()
        .Select(r => r.Building).Distinct().OrderBy(b => b).ToListAsync();

    public async Task<BookingEligibility> GetEligibilityAsync(int studentId)
    {
        var now = timeProvider.GetUtcNow().UtcDateTime;
        var localToday = DateOnly.FromDateTime(timeProvider.GetLocalNow().DateTime);
        var daysSinceMonday = ((int)localToday.DayOfWeek + 6) % 7;
        var weekStart = SystemTime.LocalDayStartUtc(localToday.AddDays(-daysSinceMonday));
        var monthStartLocal = new DateOnly(localToday.Year, localToday.Month, 1);
        var monthStart = SystemTime.LocalDayStartUtc(monthStartLocal);
        var monthEnd = SystemTime.LocalDayStartUtc(monthStartLocal.AddMonths(1));
        var enrollment = await db.Students.AsNoTracking().Where(s => s.AccountId == studentId)
            .Select(s => s.EnrollmentStatus).SingleOrDefaultAsync() ?? "";
        var policy = await db.Policies.AsNoTracking().Where(p => p.EffectiveFrom <= now &&
            (p.EffectiveTo == null || p.EffectiveTo > now))
            .OrderByDescending(p => p.EffectiveFrom).ThenByDescending(p => p.Id).FirstOrDefaultAsync();
        var delta = await (from e in db.ReputationEvents.AsNoTracking()
                           join w in db.WeeklyReputations.AsNoTracking() on e.WeeklyReputationId equals w.Id
                           where w.StudentId == studentId && e.OccurredAt >= monthStart && e.OccurredAt < monthEnd
                           select (int?)e.ScoreDelta).SumAsync() ?? 0;
        var hasUnpaidCompensation = await compensation.HasUnpaidAsync(studentId);
        var used = await db.Bookings.AsNoTracking().CountAsync(b => b.StudentId == studentId &&
            b.CreatedAt >= weekStart && b.CreatedAt < weekStart.AddDays(7) &&
            b.Status != "REJECTED" && b.Status != "CANCELLED");
        return new BookingEligibility(enrollment,
            policy is null ? null : hasUnpaidCompensation ? 0 : Math.Max(0, policy.MonthlyInitialScore + delta),
            policy?.BookingBlockBelow, policy?.WeeklyBookingLimit, used, policy is not null);
    }

    public async Task<IReadOnlyList<BookingItem>> GetBookingsAsync(
        int studentId, string? status, DateOnly date)
    {
        var now = timeProvider.GetUtcNow().UtcDateTime;
        var fromUtc = SystemTime.LocalDayStartUtc(date);
        var toUtc = date != DateOnly.MaxValue
            ? SystemTime.LocalDayStartUtc(date.AddDays(1))
            : (DateTime?)null;
        return await (from booking in db.Bookings.AsNoTracking()
                      join room in db.Rooms.AsNoTracking() on booking.RoomId equals room.Id
                      join cancellation in db.Cancellations.AsNoTracking()
                          on booking.Id equals cancellation.BookingId into cancellationGroup
                      from cancellation in cancellationGroup.DefaultIfEmpty()
                      where booking.StudentId == studentId &&
                            (status == null || booking.Status == status) &&
                            booking.EndAt > fromUtc &&
                            (!toUtc.HasValue || booking.StartAt < toUtc.Value)
                      orderby booking.StartAt descending, booking.Id descending
                      select new BookingItem(booking.Id, room.Code, room.Building, room.Floor,
                          booking.StartAt, booking.EndAt, booking.Status, booking.Purpose,
                          booking.CreatedAt,
                          (booking.Status == "PENDING" || booking.Status == "APPROVED") && booking.StartAt > now,
                          cancellation != null ? cancellation.Reason : null))
            .ToListAsync();
    }

    public async Task<long> BookAsync(int studentId, BookRoomInput input)
    {
        if (input.StartAt is null || input.EndAt is null ||
            !BookingSlots.IsExactSlot(input.StartAt.Value, input.EndAt.Value))
            throw new InvalidOperationException("Chỉ có thể đặt một slot 2 giờ từ 07:00 đến 17:00.");
        var now = timeProvider.GetUtcNow().UtcDateTime;
        var slotStart = input.StartAt.Value.UtcDateTime;
        var slotEnd = input.EndAt.Value.UtcDateTime;
        if (!BookingSlots.HasEnoughTime(slotEnd, now))
            throw new InvalidOperationException("Slot chỉ được đặt khi còn ít nhất 15 phút.");
        var actualStart = slotStart > now ? slotStart : now;
        var localToday = DateOnly.FromDateTime(timeProvider.GetLocalNow().DateTime);
        var daysSinceMonday = ((int)localToday.DayOfWeek + 6) % 7;
        var weekStart = SystemTime.LocalDayStartUtc(localToday.AddDays(-daysSinceMonday));
        var monthStartLocal = new DateOnly(localToday.Year, localToday.Month, 1);
        var monthStart = SystemTime.LocalDayStartUtc(monthStartLocal);
        var monthEnd = SystemTime.LocalDayStartUtc(monthStartLocal.AddMonths(1));

        await using var connection = new SqlConnection(_connectionString);
        await connection.OpenAsync();
        await using var command = new SqlCommand("""
            SET XACT_ABORT ON;

            IF @start_at >= @end_at
                THROW 51003, 'End time must be after start time.', 1;
            IF @start_at < @now
                THROW 51019, 'Booking must not start in the past.', 1;
            IF @end_at < DATEADD(MINUTE, 15, @now)
                THROW 51022, 'The slot has less than 15 minutes remaining.', 1;
            IF @start_at < @local_day_start OR @end_at > DATEADD(DAY, 1, @local_day_start)
                THROW 51020, 'Booking must fit within one local calendar day.', 1;

            DECLARE @initial int, @threshold int, @weeklyLimit int, @monthlyScore int;
            DECLARE @used bigint, @bookingId bigint;

            BEGIN TRANSACTION;

            SELECT TOP (1)
                @initial = p.monthly_initial_score,
                @threshold = p.booking_block_below,
                @weeklyLimit = p.weekly_booking_limit
            FROM dbo.POLICY p
            WHERE p.effective_from <= @now
              AND (p.effective_to IS NULL OR p.effective_to > @now)
            ORDER BY p.effective_from DESC, p.policy_id DESC;

            IF @initial IS NULL
                THROW 51004, 'No active booking policy.', 1;

            IF NOT EXISTS (
                SELECT 1
                FROM dbo.STUDENT s WITH (UPDLOCK, HOLDLOCK)
                JOIN dbo.ACCOUNT a ON a.account_id = s.account_id
                WHERE s.account_id = @student_id
                  AND s.enrollment_status = 'ENROLLED'
                  AND a.account_status = 'ACTIVE')
                THROW 51005, 'Student is not active.', 1;

            IF NOT EXISTS (
                SELECT 1 FROM dbo.ROOM
                WHERE room_id = @room_id AND room_status = 'AVAILABLE')
                THROW 51006, 'Room is unavailable.', 1;

            SELECT @monthlyScore = @initial + COALESCE(SUM(COALESCE(e.score_delta, 0)), 0)
            FROM dbo.WEEKLY_REPUTATION w WITH (UPDLOCK, HOLDLOCK)
            LEFT JOIN dbo.REPUTATION_EVENT e
              ON e.weekly_reputation_id = w.weekly_reputation_id
             AND e.occurred_at >= @month_start
             AND e.occurred_at < @month_end
            WHERE w.student_id = @student_id;

            IF EXISTS (
                SELECT 1 FROM dbo.ASSET_INCIDENT ai
                JOIN dbo.INSPECTION_ITEM ii ON ii.inspection_item_id = ai.inspection_item_id
                JOIN dbo.INSPECTION ins ON ins.inspection_id = ii.inspection_id
                JOIN dbo.BOOKING b ON b.booking_id = ins.booking_id
                WHERE b.student_id = @student_id
                  AND ai.fault_source = 'STUDENT'
                  AND ai.review_status = 'CONFIRMED'
                  AND ai.payos_verified_at IS NULL
            ) SET @monthlyScore = 0;

            IF @monthlyScore <= 0
                THROW 51023, 'Current reputation must be greater than zero to book.', 1;

            IF @monthlyScore < @threshold
                THROW 51007, 'Monthly reputation is below booking threshold.', 1;

            SELECT @used = COUNT_BIG(*)
            FROM dbo.BOOKING WITH (UPDLOCK, HOLDLOCK, INDEX(IX_BOOKING_student_created))
            WHERE student_id = @student_id
              AND created_at >= @week_start
              AND created_at < DATEADD(DAY, 7, @week_start)
              AND booking_status NOT IN ('REJECTED', 'CANCELLED');

            IF @used >= @weeklyLimit
                THROW 51021, 'Weekly booking limit reached.', 1;

            IF EXISTS (
                SELECT 1
                FROM dbo.BOOKING WITH (UPDLOCK, HOLDLOCK, INDEX(IX_BOOKING_room_time))
                WHERE room_id = @room_id
                  AND booking_status IN ('PENDING', 'APPROVED', 'COMPLETED')
                  AND start_at < @end_at
                  AND @slot_start_at < end_at)
                THROW 51008, 'Time slot is occupied.', 1;

            INSERT dbo.BOOKING
                (student_id, room_id, start_at, end_at, booking_status, purpose, created_at)
            VALUES
                (@student_id, @room_id, @start_at, @end_at, 'APPROVED', @purpose, @now);

            SET @bookingId = CONVERT(bigint, SCOPE_IDENTITY());
            COMMIT TRANSACTION;

            SELECT @bookingId;
            """, connection);
        command.Parameters.Add("@student_id", SqlDbType.Int).Value = studentId;
        command.Parameters.Add("@room_id", SqlDbType.Int).Value = input.RoomId;
        command.Parameters.Add("@start_at", SqlDbType.DateTime2).Value = actualStart;
        command.Parameters.Add("@slot_start_at", SqlDbType.DateTime2).Value = slotStart;
        command.Parameters.Add("@end_at", SqlDbType.DateTime2).Value = slotEnd;
        command.Parameters.Add("@now", SqlDbType.DateTime2).Value = now;
        command.Parameters.Add("@local_day_start", SqlDbType.DateTime2).Value =
            SystemTime.LocalDayStartUtc(DateOnly.FromDateTime(input.StartAt.Value.LocalDateTime));
        command.Parameters.Add("@month_start", SqlDbType.DateTime2).Value = monthStart;
        command.Parameters.Add("@month_end", SqlDbType.DateTime2).Value = monthEnd;
        command.Parameters.Add("@week_start", SqlDbType.DateTime2).Value = weekStart;
        command.Parameters.Add("@purpose", SqlDbType.NVarChar, 300).Value =
            string.IsNullOrWhiteSpace(input.Purpose) ? DBNull.Value : input.Purpose.Trim();
        return Convert.ToInt64(await command.ExecuteScalarAsync());
    }

    public async Task CancelAsync(int studentId, CancelBookingInput input)
    {
        await using var connection = new SqlConnection(_connectionString);
        await connection.OpenAsync();
        await using var command = new SqlCommand("""
            SET XACT_ABORT ON;
            BEGIN TRANSACTION;

            IF NOT EXISTS (
                SELECT 1
                FROM dbo.BOOKING WITH (UPDLOCK, HOLDLOCK)
                WHERE booking_id = @booking_id
                  AND student_id = @student_id
                  AND booking_status IN ('PENDING', 'APPROVED')
                  AND start_at > @now)
                THROW 51009, 'Booking is not owned by this student or cannot be cancelled.', 1;

            UPDATE dbo.BOOKING
            SET booking_status = 'CANCELLED'
            WHERE booking_id = @booking_id;

            INSERT dbo.CANCELLATION
                (booking_id, student_id, cancelled_at, reason, decision)
            VALUES
                (@booking_id, @student_id, @now, @reason, 'APPROVED');

            COMMIT TRANSACTION;
            """, connection);
        command.Parameters.Add("@booking_id", SqlDbType.BigInt).Value = input.BookingId;
        command.Parameters.Add("@student_id", SqlDbType.Int).Value = studentId;
        command.Parameters.Add("@now", SqlDbType.DateTime2).Value = timeProvider.GetUtcNow().UtcDateTime;
        command.Parameters.Add("@reason", SqlDbType.NVarChar, 300).Value =
            string.IsNullOrWhiteSpace(input.Reason) ? DBNull.Value : input.Reason.Trim();
        await command.ExecuteNonQueryAsync();
    }
}
