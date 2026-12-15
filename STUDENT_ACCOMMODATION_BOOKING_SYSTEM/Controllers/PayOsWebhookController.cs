using System.Text.Json;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Services;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Controllers;

[ApiController]
[AllowAnonymous]
[Route("api/payos/webhook")]
public sealed class PayOsWebhookController(IncidentPaymentService payments,
    ILogger<PayOsWebhookController> logger) : ControllerBase
{
    [HttpPost]
    [IgnoreAntiforgeryToken]
    public async Task<IActionResult> Receive()
    {
        if (Request.ContentLength is > 65536) return BadRequest();
        using var reader = new StreamReader(Request.Body);
        var rawBody = await reader.ReadToEndAsync();
        try
        {
            using var json = JsonDocument.Parse(rawBody);
            var root = json.RootElement;
            if (!root.TryGetProperty("success", out var success) ||
                success.ValueKind != JsonValueKind.True ||
                !root.TryGetProperty("code", out var code) || code.GetString() != "00")
                return Ok(new { message = "ignored" });

            var applied = await payments.ReceiveWebhookAsync(rawBody);
            if (!applied) logger.LogWarning("Webhook payOS không khớp đơn hàng đang chờ.");
            return Ok(new { message = "received" });
        }
        catch (JsonException)
        {
            return BadRequest(new { message = "Invalid webhook JSON" });
        }
        catch (Exception ex)
        {
            logger.LogWarning(ex, "Webhook payOS không hợp lệ hoặc chưa xử lý được.");
            return BadRequest(new { message = "Webhook verification failed" });
        }
    }
}
