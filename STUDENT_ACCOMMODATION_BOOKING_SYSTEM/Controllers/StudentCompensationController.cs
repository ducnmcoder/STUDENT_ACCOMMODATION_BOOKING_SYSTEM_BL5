using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Data;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Models;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Services;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Controllers;

[Authorize(Roles = "STUDENT")]
public sealed class StudentCompensationController(
    StudentCompensationRepository compensation,
    IncidentPaymentRepository orders,
    IncidentPaymentService payments,
    ILogger<StudentCompensationController> logger) : Controller
{
    [HttpGet("student/compensation")]
    public async Task<IActionResult> Index()
    {
        ViewBag.PayOsConfigured = payments.IsConfigured;
        return View(await compensation.GetForStudentAsync(StudentId()));
    }

    [HttpPost("student/compensation/{incidentId:long}/start-payment")]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> StartPayment(long incidentId)
    {
        try
        {
            await payments.StartAsync(StudentId(), incidentId);
            return RedirectToAction(nameof(Pay), new { incidentId });
        }
        catch (InvalidOperationException ex)
        {
            TempData["Error"] = ex.Message;
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Không thể tạo đơn payOS cho sự cố {IncidentId}", incidentId);
            TempData["Error"] = "Không thể tạo mã QR payOS lúc này. Vui lòng thử lại.";
        }
        return RedirectToAction(nameof(Index));
    }

    [HttpGet("student/compensation/{incidentId:long}/pay")]
    public async Task<IActionResult> Pay(long incidentId)
    {
        var incident = (await compensation.GetForStudentAsync(StudentId()))
            .FirstOrDefault(i => i.IncidentId == incidentId);
        if (incident is null) return NotFound();

        IncidentPaymentOrder? order;
        try { order = await payments.ReconcileForStudentAsync(StudentId(), incidentId); }
        catch (Exception ex)
        {
            logger.LogWarning(ex, "Chưa đồng bộ được đơn payOS cho sự cố {IncidentId}", incidentId);
            order = await orders.GetForStudentAsync(StudentId(), incidentId);
        }
        if (order is null) return RedirectToAction(nameof(Index));
        return View(new StudentPaymentPage(incident, order,
            IncidentPaymentService.QrDataUrl(order.QrPayload)));
    }

    [HttpGet("student/compensation/{incidentId:long}/payment-return")]
    public IActionResult PaymentReturn(long incidentId) => RedirectToAction(nameof(Pay), new { incidentId });

    [HttpGet("student/compensation/{incidentId:long}/payment-status")]
    public async Task<IActionResult> PaymentStatus(long incidentId)
    {
        try
        {
            var order = await payments.ReconcileForStudentAsync(StudentId(), incidentId);
            if (order is null) return NotFound();
            return Json(new { paid = order.Status == "PAID", status = order.Status });
        }
        catch (Exception ex)
        {
            logger.LogWarning(ex, "Chưa kiểm tra được trạng thái payOS {IncidentId}", incidentId);
            return StatusCode(503, new { message = "Đang chờ kết quả thanh toán từ payOS." });
        }
    }

    private int StudentId() => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
}
