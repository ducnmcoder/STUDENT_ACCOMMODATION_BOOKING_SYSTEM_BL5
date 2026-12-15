namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Models;

public sealed record IncidentPaymentOrder(
    long OrderCode, long IncidentId, int StudentId, long Amount, string Status,
    string? PaymentLinkId, string? CheckoutUrl, string? QrPayload,
    DateTime CreatedAt, DateTime? PaidAt);
