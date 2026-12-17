namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Helpers;

/// <summary>
/// Chuyển đổi thời gian lưu trong SQL Server (UTC, cột DATETIME2 không có Kind)
/// sang múi giờ hiện tại của máy chạy ứng dụng.
/// </summary>
public static class SystemTime
{
    public static DateTime ToMachineLocal(DateTime utcValue)
    {
        var utc = utcValue.Kind == DateTimeKind.Utc
            ? utcValue
            : DateTime.SpecifyKind(utcValue, DateTimeKind.Utc);

        return utc.ToLocalTime();
    }

    public static DateTime LocalDayStartUtc(DateOnly date)
    {
        var localStart = DateTime.SpecifyKind(
            date.ToDateTime(TimeOnly.MinValue),
            DateTimeKind.Local);

        return localStart.ToUniversalTime();
    }

    public static (DateTime Start, DateTime End) LocalMonthBoundsUtc(DateTime utcValue)
    {
        var local = ToMachineLocal(utcValue);
        var month = new DateOnly(local.Year, local.Month, 1);
        return (LocalDayStartUtc(month), LocalDayStartUtc(month.AddMonths(1)));
    }

    public static DateTime AsUtc(DateTime value) =>
        value.Kind == DateTimeKind.Utc
            ? value
            : DateTime.SpecifyKind(value, DateTimeKind.Utc);
}
