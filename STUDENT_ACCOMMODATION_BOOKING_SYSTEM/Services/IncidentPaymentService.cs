using PayOS.Models.V2.PaymentRequests;
using QRCoder;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Data;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Models;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Services;

public sealed class IncidentPaymentService(PayOsGateway gateway, IncidentPaymentRepository orders)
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
                    string.IsNullOrWhiteSpace(link.PaymentLinkId) ||
                    string.IsNullOrWhiteSpace(link.CheckoutUrl))
                    throw new InvalidOperationException("payOS trả về thông tin đơn hàng không khớp.");
                await orders.SaveLinkAsync(order.OrderCode, link.PaymentLinkId,
                    link.CheckoutUrl, link.QrCode);
            }
            catch
            {
                // The create request may have succeeded before the response was lost.
                // Recover by the same order code; never create a second charge here.
                try
                {
                    var existing = await gateway.GetAsync(order.OrderCode);
                    if (existing.OrderCode == order.OrderCode && existing.Amount == order.Amount &&
                        !string.IsNullOrWhiteSpace(existing.Id))
                    {
                        await orders.SaveLinkAsync(order.OrderCode, existing.Id,
                            $"https://pay.payos.vn/web/{existing.Id}", null);
                        await ReconcileAsync(order);
                    }
                    else throw;
                }
                catch
                {
                    throw new InvalidOperationException("Chưa tạo được mã thanh toán payOS. Vui lòng thử lại.");
                }
            }
        }
        return (await orders.GetForStudentAsync(studentId, incidentId))!;
    }

    public async Task<IncidentPaymentOrder?> ReconcileForStudentAsync(int studentId, long incidentId)
    {
        var order = await orders.GetForStudentAsync(studentId, incidentId);
        if (order is null || order.Status == "PAID" || !IsConfigured) return order;
        await ReconcileAsync(order);
        return await orders.GetForStudentAsync(studentId, incidentId);
    }

    public async Task ReconcileOrderAsync(long orderCode)
    {
        if (!IsConfigured) return;
        var order = await orders.GetByCodeAsync(orderCode);
        if (order is not null && order.Status is ("CREATING" or "PENDING")) await ReconcileAsync(order);
    }

    private async Task ReconcileAsync(IncidentPaymentOrder order)
    {
        var remote = await gateway.GetAsync(order.OrderCode);
        if (remote.OrderCode != order.OrderCode || remote.Amount != order.Amount ||
            (order.PaymentLinkId is not null && remote.Id != order.PaymentLinkId))
            throw new InvalidOperationException("Thông tin giao dịch payOS không khớp.");

        if (order.Status == "CREATING" && !string.IsNullOrWhiteSpace(remote.Id))
            await orders.SaveLinkAsync(order.OrderCode, remote.Id,
                $"https://pay.payos.vn/web/{remote.Id}", null);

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
        if (order is null) return false; // payOS sample webhook or another merchant order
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
