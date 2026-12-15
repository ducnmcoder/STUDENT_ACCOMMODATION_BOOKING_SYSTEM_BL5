using Microsoft.Data.SqlClient;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Models;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Data;

public sealed class StudentCompensationRepository(IConfiguration configuration)
{
    private readonly string _connectionString = configuration.GetConnectionString("AccommodationDb")
        ?? throw new InvalidOperationException("Missing connection string.");

    public async Task<List<StudentCompensationItem>> GetForStudentAsync(int studentId)
    {
        var items = new List<StudentCompensationItem>();
        await using var connection = new SqlConnection(_connectionString);
        await connection.OpenAsync();
        await using var command = new SqlCommand("""
            SELECT ai.incident_id, ra.asset_name, ra.asset_tag, r.room_code,
                   ai.incident_type, ai.reported_at, ai.compensation_amount,
                   ai.compensation_paid_at, ai.payos_verified_at,
                   ai.compensation_note
            FROM dbo.ASSET_INCIDENT ai
            JOIN dbo.INSPECTION_ITEM ii ON ii.inspection_item_id = ai.inspection_item_id
            JOIN dbo.INSPECTION ins ON ins.inspection_id = ii.inspection_id
            JOIN dbo.BOOKING b ON b.booking_id = ins.booking_id
            JOIN dbo.ROOM_ASSET ra ON ra.asset_id = ii.asset_id
            JOIN dbo.ROOM r ON r.room_id = b.room_id
            WHERE b.student_id = @studentId
              AND ai.fault_source = 'STUDENT'
              AND ai.review_status = 'CONFIRMED'
            ORDER BY ai.reported_at DESC, ai.incident_id DESC
            """, connection);
        command.Parameters.AddWithValue("@studentId", studentId);
        await using var reader = await command.ExecuteReaderAsync();
        while (await reader.ReadAsync())
        {
            items.Add(new StudentCompensationItem
            {
                IncidentId = reader.GetInt64(0),
                AssetName = reader.GetString(1),
                AssetTag = reader.GetString(2),
                RoomCode = reader.GetString(3),
                IncidentType = reader.GetString(4),
                ReportedAt = reader.GetDateTime(5),
                CompensationAmount = reader.IsDBNull(6) ? null : reader.GetDecimal(6),
                CompensationPaidAt = reader.IsDBNull(7) ? null : reader.GetDateTime(7),
                PayOsVerifiedAt = reader.IsDBNull(8) ? null : reader.GetDateTime(8),
                CompensationNote = reader.IsDBNull(9) ? null : reader.GetString(9)
            });
        }
        return items;
    }

    public async Task<bool> HasUnpaidAsync(int studentId)
    {
        await using var connection = new SqlConnection(_connectionString);
        await connection.OpenAsync();
        await using var command = new SqlCommand("""
            SELECT CASE WHEN EXISTS (
                SELECT 1 FROM dbo.ASSET_INCIDENT ai
                JOIN dbo.INSPECTION_ITEM ii ON ii.inspection_item_id = ai.inspection_item_id
                JOIN dbo.INSPECTION ins ON ins.inspection_id = ii.inspection_id
                JOIN dbo.BOOKING b ON b.booking_id = ins.booking_id
                WHERE b.student_id = @studentId
                  AND ai.fault_source = 'STUDENT'
                  AND ai.review_status = 'CONFIRMED'
                  AND ai.payos_verified_at IS NULL
            ) THEN 1 ELSE 0 END
            """, connection);
        command.Parameters.AddWithValue("@studentId", studentId);
        return Convert.ToInt32(await command.ExecuteScalarAsync()) == 1;
    }

}
