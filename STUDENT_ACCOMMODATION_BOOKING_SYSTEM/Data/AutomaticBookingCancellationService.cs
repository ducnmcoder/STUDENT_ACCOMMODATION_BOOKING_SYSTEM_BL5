using System.Data;
using Microsoft.Data.SqlClient;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Helpers;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Data;

public sealed class AutomaticBookingCancellationService(
    IConfiguration configuration,
    TimeProvider timeProvider,
    ILogger<AutomaticBookingCancellationService> logger)
{
    private readonly string _connectionString = configuration.GetConnectionString("AccommodationDb")
        ?? throw new InvalidOperationException("Missing connection string.");

    public async Task<int> CancelBlockedFutureBookingsAsync(CancellationToken cancellationToken = default)
    {
        var now = timeProvider.GetUtcNow().UtcDateTime;
        var today = DateOnly.FromDateTime(timeProvider.GetLocalNow().DateTime);
        var monthStartLocal = new DateOnly(today.Year, today.Month, 1);
        var monthStart = SystemTime.LocalDayStartUtc(monthStartLocal);
        var monthEnd = SystemTime.LocalDayStartUtc(monthStartLocal.AddMonths(1));

        await using var connection = new SqlConnection(_connectionString);
        await connection.OpenAsync(cancellationToken);
        await using var command = new SqlCommand("""
            SET XACT_ABORT ON;
            SET NOCOUNT ON;
            BEGIN TRANSACTION;

            DECLARE @cancelled TABLE (booking_id bigint PRIMARY KEY, student_id int NOT NULL);

            ;WITH candidates AS (
                SELECT DISTINCT b.student_id
                FROM dbo.BOOKING b
                WHERE b.booking_status IN ('PENDING', 'APPROVED')
                  AND b.start_at > @now
                  AND NOT EXISTS (SELECT 1 FROM dbo.ATTENDANCE a WHERE a.booking_id = b.booking_id)
                  AND NOT EXISTS (SELECT 1 FROM dbo.CHECKOUT c WHERE c.booking_id = b.booking_id)
            ), blocked AS (
                SELECT candidate.student_id
                FROM candidates candidate
                CROSS APPLY (
                    SELECT TOP (1) p.monthly_initial_score
                    FROM dbo.POLICY p
                    WHERE p.effective_from <= @now
                      AND (p.effective_to IS NULL OR p.effective_to > @now)
                    ORDER BY p.effective_from DESC, p.policy_id DESC
                ) policy
                OUTER APPLY (
                    SELECT COALESCE(SUM(e.score_delta), 0) AS monthly_delta
                    FROM dbo.REPUTATION_EVENT e
                    JOIN dbo.WEEKLY_REPUTATION wr
                      ON wr.weekly_reputation_id = e.weekly_reputation_id
                    WHERE wr.student_id = candidate.student_id
                      AND e.occurred_at >= @monthStart AND e.occurred_at < @monthEnd
                ) reputation
                WHERE policy.monthly_initial_score + reputation.monthly_delta <= 0
                   OR EXISTS (
                       SELECT 1
                       FROM dbo.ASSET_INCIDENT ai
                       JOIN dbo.INSPECTION_ITEM ii ON ii.inspection_item_id = ai.inspection_item_id
                       JOIN dbo.INSPECTION ins ON ins.inspection_id = ii.inspection_id
                       JOIN dbo.BOOKING original ON original.booking_id = ins.booking_id
                       WHERE original.student_id = candidate.student_id
                         AND ai.fault_source = 'STUDENT'
                         AND ai.review_status = 'CONFIRMED'
                         AND ai.payos_verified_at IS NULL
                   )
            )
            UPDATE booking
            SET booking_status = 'CANCELLED'
            OUTPUT INSERTED.booking_id, INSERTED.student_id
                INTO @cancelled (booking_id, student_id)
            FROM dbo.BOOKING booking
            JOIN blocked ON blocked.student_id = booking.student_id
            WHERE booking.booking_status IN ('PENDING', 'APPROVED')
              AND booking.start_at > @now
              AND NOT EXISTS (SELECT 1 FROM dbo.ATTENDANCE a WHERE a.booking_id = booking.booking_id)
              AND NOT EXISTS (SELECT 1 FROM dbo.CHECKOUT c WHERE c.booking_id = booking.booking_id);

            INSERT dbo.CANCELLATION
                (booking_id, student_id, cancelled_at, reason, decision, recorded_at)
            SELECT booking_id, student_id, @now,
                   N'Tự động hủy vì điểm uy tín hiện tại bằng 0 hoặc thấp hơn.',
                   'APPROVED', @now
            FROM @cancelled;

            COMMIT TRANSACTION;
            SELECT COUNT(*) FROM @cancelled;
            """, connection);
        command.Parameters.Add("@now", SqlDbType.DateTime2).Value = now;
        command.Parameters.Add("@monthStart", SqlDbType.DateTime2).Value = monthStart;
        command.Parameters.Add("@monthEnd", SqlDbType.DateTime2).Value = monthEnd;
        var count = Convert.ToInt32(await command.ExecuteScalarAsync(cancellationToken));
        if (count > 0)
            logger.LogInformation("Đã tự động hủy {Count} lượt đặt tương lai vì điểm uy tín bằng 0", count);
        return count;
    }

    public async Task CancelSafelyAsync(CancellationToken cancellationToken = default)
    {
        try
        {
            await CancelBlockedFutureBookingsAsync(cancellationToken);
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception exception)
        {
            logger.LogError(exception, "Không thể tự động hủy các lượt đặt khi điểm uy tín bằng 0");
        }
    }
}

public sealed class AutomaticBookingCancellationBackgroundService(
    IServiceScopeFactory scopeFactory,
    ILogger<AutomaticBookingCancellationBackgroundService> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(TimeSpan.FromMinutes(1));
        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                using var scope = scopeFactory.CreateScope();
                await scope.ServiceProvider.GetRequiredService<AutomaticBookingCancellationService>()
                    .CancelSafelyAsync(stoppingToken);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                break;
            }
            catch (Exception exception)
            {
                logger.LogError(exception, "Tác vụ kiểm tra điểm uy tín và hủy lượt đặt thất bại");
            }

            try { await timer.WaitForNextTickAsync(stoppingToken); }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested) { break; }
        }
    }
}
