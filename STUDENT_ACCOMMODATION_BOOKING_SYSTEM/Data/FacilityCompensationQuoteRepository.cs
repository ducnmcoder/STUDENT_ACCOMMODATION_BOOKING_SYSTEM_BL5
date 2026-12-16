using Microsoft.Data.SqlClient;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Data;

public sealed class FacilityCompensationQuoteRepository(IConfiguration configuration, TimeProvider timeProvider)
{
    private readonly string _connectionString = configuration.GetConnectionString("AccommodationDb")
        ?? throw new InvalidOperationException("Missing connection string.");

    public async Task QuoteAsync(long incidentId, int staffId, long amount, string? note)
    {
        if (amount is < 10_000 or > 2_000_000_000)
            throw new InvalidOperationException("Số tiền đền bù phải là số nguyên VND từ 10.000đ đến 2 tỷ đồng.");
        if (string.IsNullOrWhiteSpace(note) || note.Length > 300)
            throw new InvalidOperationException("Vui lòng ghi căn cứ định giá, tối đa 300 ký tự.");

        await using var connection = new SqlConnection(_connectionString);
        await connection.OpenAsync();
        await using var transaction = (SqlTransaction)await connection.BeginTransactionAsync();
        decimal? oldAmount;
        await using (var lookup = new SqlCommand("""
            SELECT compensation_amount FROM dbo.ASSET_INCIDENT WITH (UPDLOCK, HOLDLOCK)
            WHERE incident_id=@incidentId AND fault_source='STUDENT'
              AND review_status='CONFIRMED' AND payos_verified_at IS NULL
            """, connection, transaction))
        {
            lookup.Parameters.AddWithValue("@incidentId", incidentId);
            await using var reader = await lookup.ExecuteReaderAsync();
            if (!await reader.ReadAsync())
                throw new InvalidOperationException("Chỉ định giá sự cố do sinh viên gây ra đã được Admin duyệt và chưa thanh toán.");
            oldAmount = reader.IsDBNull(0) ? null : reader.GetDecimal(0);
        }
        await using (var check = new SqlCommand("""
            SELECT COUNT_BIG(*) FROM dbo.INCIDENT_PAYMENT_ORDER WITH (UPDLOCK, HOLDLOCK)
            WHERE incident_id=@incidentId
            """, connection, transaction))
        {
            check.Parameters.AddWithValue("@incidentId", incidentId);
            if (Convert.ToInt64(await check.ExecuteScalarAsync()) > 0)
                throw new InvalidOperationException("Sự cố đã phát hành mã thanh toán payOS; không thể đổi báo giá.");
        }
        await using (var update = new SqlCommand("""
            UPDATE dbo.ASSET_INCIDENT
            SET compensation_amount=@amount, compensation_note=@note,
                facility_handled_at=COALESCE(facility_handled_at, @now)
            WHERE incident_id=@incidentId
            """, connection, transaction))
        {
            update.Parameters.AddWithValue("@incidentId", incidentId);
            update.Parameters.AddWithValue("@amount", amount);
            update.Parameters.AddWithValue("@note", (object?)note?.Trim() ?? DBNull.Value);
            update.Parameters.AddWithValue("@now", timeProvider.GetUtcNow().UtcDateTime);
            await update.ExecuteNonQueryAsync();
        }
        if (oldAmount is null)
        await using (var assetUpdate = new SqlCommand("""
            UPDATE ra
            SET asset_status = 'MAINTENANCE', updated_by_staff_id = @staffId
            FROM dbo.ROOM_ASSET ra
            JOIN dbo.INSPECTION_ITEM ii ON ii.asset_id = ra.asset_id
            JOIN dbo.ASSET_INCIDENT ai ON ai.inspection_item_id = ii.inspection_item_id
            WHERE ai.incident_id = @incidentId
              AND ra.asset_status <> 'RETIRED' AND ra.deleted_at IS NULL
            """, connection, transaction))
        {
            assetUpdate.Parameters.AddWithValue("@incidentId", incidentId);
            assetUpdate.Parameters.AddWithValue("@staffId", staffId);
            await assetUpdate.ExecuteNonQueryAsync();
        }
        await using (var audit = new SqlCommand("""
            INSERT dbo.AUDIT_LOG
                (performed_by_account_id, action_type, target_entity, target_key,
                 occurred_at, before_summary, after_summary)
            VALUES (@staffId, 'QUOTE_COMPENSATION', 'ASSET_INCIDENT',
                    CONVERT(varchar(100), @incidentId), @now, @before, @after)
            """, connection, transaction))
        {
            audit.Parameters.AddWithValue("@staffId", staffId);
            audit.Parameters.AddWithValue("@incidentId", incidentId);
            audit.Parameters.AddWithValue("@now", timeProvider.GetUtcNow().UtcDateTime);
            audit.Parameters.AddWithValue("@before", (object?)oldAmount?.ToString() ?? DBNull.Value);
            audit.Parameters.AddWithValue("@after", $"{amount} VND; {note?.Trim()}");
            await audit.ExecuteNonQueryAsync();
        }
        await transaction.CommitAsync();
    }
}
