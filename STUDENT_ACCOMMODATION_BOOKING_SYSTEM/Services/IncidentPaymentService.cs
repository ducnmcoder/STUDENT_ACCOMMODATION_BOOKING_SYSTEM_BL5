using PayOS.Models.V2.PaymentRequests;
using QRCoder;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Data;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Models;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Services;

public sealed class IncidentPaymentService(
    PayOsGateway gateway,
    IncidentPaymentRepository orders,
    ILogger<IncidentPaymentService> logger)
{
    public bool IsConfigured => gateway.IsConfigured;

    public async Task<IncidentPaymentOrder> StartAsync(int studentId, long incidentId)
    {
        if (!IsConfigured)
            throw new InvalidOperationException("Chưa cấu hình khóa payOS hoặc URL ứng dụng.");
        var order = await orders.BeginAsync(studentId, incidentId);
        if (order.Status == "CREATING")
        {
            try
            {
                var link = await gateway.CreateAsync(order.OrderCode, order.Amount, incidentId);
                if (link.OrderCode != order.OrderCode || link.Amount != order.Amount ||
                    link.Status != PaymentLinkStatus.Pending ||
                    string.IsNullOrWhiteSpace(link.PaymentLinkId) ||
                    string.IsNullOrWhiteSpace(link.CheckoutUrl) ||
                    string.IsNullOrWhiteSpace(link.QrCode))
                    throw new InvalidOperationException("payOS trả về thông tin đơn hàng không khớp.");
                await orders.SaveLinkAsync(order.OrderCode, link.PaymentLinkId,
                    link.CheckoutUrl, link.QrCode);
            }
            catch (Exception exception)
            {
                // An order code may belong to an older payment in this payOS channel.
                // Without the link ID returned by this create request, it is unsafe to recover by code.
                logger.LogWarning(exception, "Không thể tạo link payOS cho mã đơn {OrderCode}", order.OrderCode);
                await orders.SetStatusAsync(order.OrderCode, "FAILED");
                throw new InvalidOperationException("Chưa tạo được mã thanh toán payOS. Vui lòng thử lại.");
            }
        }
        return (await orders.GetForStudentAsync(studentId, incidentId))!;
    }

    public async Task<IncidentPaymentOrder?> ReconcileForStudentAsync(int studentId, long incidentId)
    {
        var order = await orders.GetForStudentAsync(studentId, incidentId);
        if (order is null || order.Status != "PENDING" ||
            string.IsNullOrWhiteSpace(order.PaymentLinkId) || !IsConfigured) return order;
        await ReconcileAsync(order);
        return await orders.GetForStudentAsync(studentId, incidentId);
    }

    public async Task ReconcileOrderAsync(long orderCode)
    {
        if (!IsConfigured) return;
        var order = await orders.GetByCodeAsync(orderCode);
        if (order is { Status: "PENDING", PaymentLinkId: not null }) await ReconcileAsync(order);
    }

    private async Task ReconcileAsync(IncidentPaymentOrder order)
    {
        var remote = await gateway.GetAsync(order.OrderCode);
        if (string.IsNullOrWhiteSpace(order.PaymentLinkId) ||
            remote.OrderCode != order.OrderCode || remote.Amount != order.Amount ||
            remote.Id != order.PaymentLinkId)
            throw new InvalidOperationException("Thông tin giao dịch payOS không khớp.");

        if (remote.Status == PaymentLinkStatus.Paid && remote.AmountPaid >= order.Amount)
            await orders.MarkPaidAsync(order.OrderCode, order.Amount, remote.Id);
        else if (remote.Status == PaymentLinkStatus.Cancelled)
            await orders.SetStatusAsync(order.OrderCode, "CANCELLED");
        else if (remote.Status == PaymentLinkStatus.Expired)
            await orders.SetStatusAsync(order.OrderCode, "EXPIRED");
        else if (remote.Status == PaymentLinkStatus.Failed)
            await orders.SetStatusAsync(order.OrderCode, "FAILED");
        else
            await orders.TouchAsync(order.OrderCode);
    }

    public async Task<bool> ReceiveWebhookAsync(string rawBody)
    {
        var verified = await gateway.VerifyWebhookAsync(rawBody);
        if (verified.Code != "00" || verified.Currency != "VND") return false;
        var order = await orders.GetByCodeAsync(verified.OrderCode);
        if (order is null || order.Status != "PENDING" ||
            string.IsNullOrWhiteSpace(order.PaymentLinkId) ||
            order.PaymentLinkId != verified.PaymentLinkId) return false;
        if (verified.Amount != order.Amount) return false;
        return await orders.MarkPaidAsync(order.OrderCode, verified.Amount, verified.PaymentLinkId);
    }

    public static string? QrDataUrl(string? payload)
    {
        if (string.IsNullOrWhiteSpace(payload)) return null;
        using var generator = new QRCodeGenerator();
        using var data = generator.CreateQrCode(payload, QRCodeGenerator.ECCLevel.M);
        var png = new PngByteQRCode(data).GetGraphic(8);
        return "data:image/png;base64," + Convert.ToBase64String(png);
    }
}
