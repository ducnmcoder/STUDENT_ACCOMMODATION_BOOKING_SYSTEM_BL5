namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Models;

public sealed class ReputationViewModel
{
    public int? CurrentMonthlyScore { get; set; }
    public bool HasUnpaidCompensation { get; set; }
    public List<ReputationEventItem> Events { get; } = [];
}

public sealed class AdminReputationViewModel
{
    public List<StudentReputationItem> Weeks { get; } = [];
    public List<AdminReputationEventItem> Events { get; } = [];
}

public sealed record ReputationEventItem(string EventType, int ScoreDelta, DateTime OccurredAt, string? Notes, long? BookingId);
public sealed record StudentReputationItem(int StudentId, string StudentCode, string FullName, DateTime WeekStart, int CurrentScore, bool BookingBlocked);
public sealed record AdminReputationEventItem(string StudentCode, string FullName, DateTime WeekStart, string EventType, int ScoreDelta, DateTime OccurredAt, string ReasonCode, string? Notes);
