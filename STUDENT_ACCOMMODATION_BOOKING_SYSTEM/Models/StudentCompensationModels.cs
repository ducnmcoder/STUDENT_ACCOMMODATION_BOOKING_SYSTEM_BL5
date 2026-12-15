namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Models;

public sealed class StudentCompensationItem
{
    public long IncidentId { get; init; }
    public string AssetName { get; init; } = "";
    public string AssetTag { get; init; } = "";
    public string RoomCode { get; init; } = "";
    public string IncidentType { get; init; } = "";
    public DateTime ReportedAt { get; init; }
    public decimal? CompensationAmount { get; init; }
    public DateTime? CompensationPaidAt { get; init; }
    public DateTime? PayOsVerifiedAt { get; init; }
    public string? CompensationNote { get; init; }
}

public sealed record StudentPaymentPage(StudentCompensationItem Incident,
    IncidentPaymentOrder Order, string? QrImageDataUrl);
