using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Data;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Services;

public sealed class PayOsReconciliationBackgroundService(
    IServiceScopeFactory scopes, ILogger<PayOsReconciliationBackgroundService> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(TimeSpan.FromMinutes(1));
        while (await timer.WaitForNextTickAsync(stoppingToken))
        {
            using var scope = scopes.CreateScope();
            var service = scope.ServiceProvider.GetRequiredService<IncidentPaymentService>();
            if (!service.IsConfigured) continue;
            var repository = scope.ServiceProvider.GetRequiredService<IncidentPaymentRepository>();
            try
            {
                foreach (var order in await repository.GetPendingAsync())
                {
                    try { await service.ReconcileOrderAsync(order.OrderCode); }
                    catch (Exception ex)
                    {
                        logger.LogWarning(ex, "Chưa đối soát được đơn payOS {OrderCode}", order.OrderCode);
                    }
                }
            }
            catch (Exception ex)
            {
                logger.LogWarning(ex, "Chưa lấy được danh sách đơn payOS chờ thanh toán.");
            }
        }
    }
}
