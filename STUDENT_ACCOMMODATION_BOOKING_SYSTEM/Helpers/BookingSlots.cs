namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Helpers;

public static class BookingSlots
{
    public static readonly int[] StartHours = [7, 9, 11, 13, 15];

    public static (DateTime StartAt, DateTime EndAt) OnDate(DateOnly date, int startHour)
    {
        var start = DateTime.SpecifyKind(date.ToDateTime(new TimeOnly(startHour, 0)), DateTimeKind.Local);
        return (start.ToUniversalTime(), start.AddHours(2).ToUniversalTime());
    }

    public static bool IsExactSlot(DateTimeOffset startAt, DateTimeOffset endAt)
    {
        var localStart = startAt.LocalDateTime;
        var localEnd = endAt.LocalDateTime;
        return StartHours.Contains(localStart.Hour)
            && localStart.TimeOfDay == TimeSpan.FromHours(localStart.Hour)
            && localEnd == localStart.AddHours(2);
    }

    public static bool HasEnoughTime(DateTime slotEndUtc, DateTime nowUtc) =>
        slotEndUtc >= nowUtc.AddMinutes(15);
}
