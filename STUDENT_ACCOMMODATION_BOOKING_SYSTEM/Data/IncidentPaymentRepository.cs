using Microsoft.Data.SqlClient;
using System.Security.Cryptography;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Models;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Data;

public sealed class IncidentPaymentRepository(IConfiguration configuration, TimeProvider timeProvider)
{
    private readonly string _connectionString = configuration.GetConnectionString("AccommodationDb")
        ?? throw new InvalidOperationException("Missing connection string.");

    private SqlConnection Connection() => new(_connectionString);

    private static IncidentPaymentOrder Read(SqlDataReader reader) => new(
        reader.GetInt64(0), reader.GetInt64(1), reader.GetInt32(2), reader.GetInt64(3),
        reader.GetString(4), reader.IsDBNull(5) ? null : reader.GetString(5),
        reader.IsDBNull(6) ? null : reader.GetString(6),
        reader.IsDBNull(7) ? null : reader.GetString(7), reader.GetDateTime(8),
        reader.IsDBNull(9) ? null : reader.GetDateTime(9));

    public async Task<IncidentPaymentOrder> BeginAsync(int studentId, long incidentId)
    {
        await using var connection = Connection();
        await connection.OpenAsync();
        await using var transaction = (SqlTransaction)await connection.BeginTransactionAsync();
        var now = timeProvider.GetUtcNow().UtcDateTime;
        long quotedAmount;

        await using (var quote = new SqlCommand("""
            SELECT ai.compensation_amount
            FROM dbo.ASSET_INCIDENT ai WITH (UPDLOCK, HOLDLOCK)
            JOIN dbo.INSPECTION_ITEM ii ON ii.inspection_item_id = ai.inspection_item_id
            JOIN dbo.INSPECTION ins ON ins.inspection_id = ii.inspection_id
            JOIN dbo.BOOKING b ON b.booking_id = ins.booking_id
            WHERE ai.incident_id = @incidentId AND b.student_id = @studentId
              AND ai.fault_source = 'STUDENT' AND ai.review_status = 'CONFIRMED'
              AND ai.payos_verified_at IS NULL
            """, connection, transaction))
        {
            quote.Parameters.AddWithValue("@incidentId", incidentId);
            quote.Parameters.AddWithValue("@studentId", studentId);
            var value = await quote.ExecuteScalarAsync();
            if (value is not decimal amount || amount < 1 || amount > 2_000_000_000 || amount != decimal.Truncate(amount))
                throw new InvalidOperationException("Sự cố chưa có báo giá VND hợp lệ hoặc đã thanh toán.");
            quotedAmount = (long)amount;
        }

        await using (var active = new SqlCommand("""
            SELECT TOP (1) payos_order_code, incident_id, student_id, amount, status,
                payment_link_id, checkout_url, qr_payload, created_at, paid_at
            FROM dbo.INCIDENT_PAYMENT_ORDER WITH (UPDLOCK, HOLDLOCK)
            WHERE incident_id = @incidentId AND status IN ('CREATING','PENDING')
            ORDER BY order_code DESC
            """, connection, transaction))
        {
            active.Parameters.AddWithValue("@incidentId", incidentId);
            await using var reader = await active.ExecuteReaderAsync();
            if (await reader.ReadAsync())
            {
                var order = Read(reader);
                await reader.CloseAsync();
                await transaction.CommitAsync();
                return order;
            }
        }

        var payOsOrderCode = RandomNumberGenerator.GetInt32(10_000_000, 70_000_000) * 1000L
            + RandomNumberGenerator.GetInt32(0, 1000);
        await using var insert = new SqlCommand("""
            INSERT dbo.INCIDENT_PAYMENT_ORDER
                (incident_id, student_id, amount, status, created_at, updated_at, payos_order_code)
            OUTPUT INSERTED.payos_order_code
            SELECT ai.incident_id, @studentId, CONVERT(bigint, ai.compensation_amount),
                   'CREATING', @now, @now, @payOsOrderCode
            FROM dbo.ASSET_INCIDENT ai
            WHERE ai.incident_id = @incidentId AND ai.payos_verified_at IS NULL
            """, connection, transaction);
        insert.Parameters.AddWithValue("@incidentId", incidentId);
        insert.Parameters.AddWithValue("@studentId", studentId);
        insert.Parameters.AddWithValue("@now", now);
        insert.Parameters.AddWithValue("@payOsOrderCode", payOsOrderCode);
        var orderCode = Convert.ToInt64(await insert.ExecuteScalarAsync());
        await transaction.CommitAsync();
        return new IncidentPaymentOrder(orderCode, incidentId, studentId,
            quotedAmount, "CREATING", null, null, null, now, null);
    }

    public async Task<IncidentPaymentOrder?> GetForStudentAsync(int studentId, long incidentId)
    {
        await using var connection = Connection();
        await connection.OpenAsync();
        await using var command = new SqlCommand("""
            SELECT TOP (1) payos_order_code, incident_id, student_id, amount, status,
                payment_link_id, checkout_url, qr_payload, created_at, paid_at
            FROM dbo.INCIDENT_PAYMENT_ORDER
            WHERE incident_id=@incidentId AND student_id=@studentId
            ORDER BY CASE WHEN status='PAID' THEN 0 ELSE 1 END, order_code DESC
            """, connection);
        command.Parameters.AddWithValue("@incidentId", incidentId);
        command.Parameters.AddWithValue("@studentId", studentId);
        await using var reader = await command.ExecuteReaderAsync();
        return await reader.ReadAsync() ? Read(reader) : null;
    }

    public async Task<IncidentPaymentOrder?> GetByCodeAsync(long orderCode)
    {
        await using var connection = Connection();
        await connection.OpenAsync();
        await using var command = new SqlCommand("""
            SELECT payos_order_code, incident_id, student_id, amount, status,
                payment_link_id, checkout_url, qr_payload, created_at, paid_at
            FROM dbo.INCIDENT_PAYMENT_ORDER WHERE payos_order_code=@orderCode
            """, connection);
        command.Parameters.AddWithValue("@orderCode", orderCode);
        await using var reader = await command.ExecuteReaderAsync();
        return await reader.ReadAsync() ? Read(reader) : null;
    }

    public async Task<List<IncidentPaymentOrder>> GetPendingAsync(int limit = 10)
    {
        var result = new List<IncidentPaymentOrder>();
        await using var connection = Connection();
        await connection.OpenAsync();
        await using var command = new SqlCommand("""
            SELECT TOP (@limit) payos_order_code, incident_id, student_id, amount, status,
                payment_link_id, checkout_url, qr_payload, created_at, paid_at
            FROM dbo.INCIDENT_PAYMENT_ORDER
            WHERE status = 'PENDING' AND payment_link_id IS NOT NULL
            ORDER BY updated_at, order_code
            """, connection);
        command.Parameters.AddWithValue("@limit", Math.Clamp(limit, 1, 50));
        await using var reader = await command.ExecuteReaderAsync();
        while (await reader.ReadAsync()) result.Add(Read(reader));
        return result;
    }

    public async Task SaveLinkAsync(long orderCode, string paymentLinkId, string checkoutUrl, string? qrPayload)
    {
        await using var connection = Connection();
        await connection.OpenAsync();
        await using var command = new SqlCommand("""
            UPDATE dbo.INCIDENT_PAYMENT_ORDER
            SET payment_link_id=@paymentLinkId, checkout_url=@checkoutUrl,
                qr_payload=COALESCE(@qrPayload, qr_payload),
                status=CASE WHEN status='CREATING' THEN 'PENDING' ELSE status END,
                updated_at=@now
            WHERE payos_order_code=@orderCode AND status IN ('CREATING','PENDING','PAID')
              AND (payment_link_id IS NULL OR payment_link_id=@paymentLinkId)
            """, connection);
        command.Parameters.AddWithValue("@orderCode", orderCode);
        command.Parameters.AddWithValue("@paymentLinkId", paymentLinkId);
        command.Parameters.AddWithValue("@checkoutUrl", checkoutUrl);
        command.Parameters.AddWithValue("@qrPayload", (object?)qrPayload ?? DBNull.Value);
        command.Parameters.AddWithValue("@now", timeProvider.GetUtcNow().UtcDateTime);
        if (await command.ExecuteNonQueryAsync() != 1)
            throw new InvalidOperationException("Không thể lưu mã thanh toán payOS.");
    }

    public async Task SetStatusAsync(long orderCode, string status)
    {
        if (status is not ("CANCELLED" or "EXPIRED" or "FAILED")) return;
        await using var connection = Connection();
        await connection.OpenAsync();
        await using var command = new SqlCommand("""
            UPDATE dbo.INCIDENT_PAYMENT_ORDER SET status=@status, updated_at=@now
            WHERE payos_order_code=@orderCode AND status IN ('CREATING','PENDING')
            """, connection);
        command.Parameters.AddWithValue("@orderCode", orderCode);
        command.Parameters.AddWithValue("@status", status);
        command.Parameters.AddWithValue("@now", timeProvider.GetUtcNow().UtcDateTime);
        await command.ExecuteNonQueryAsync();
    }

    public async Task TouchAsync(long orderCode)
    {
        await using var connection = Connection();
        await connection.OpenAsync();
        await using var command = new SqlCommand("""
            UPDATE dbo.INCIDENT_PAYMENT_ORDER SET updated_at=@now
            WHERE payos_order_code=@orderCode AND status='PENDING'
            """, connection);
        command.Parameters.AddWithValue("@orderCode", orderCode);
        command.Parameters.AddWithValue("@now", timeProvider.GetUtcNow().UtcDateTime);
        await command.ExecuteNonQueryAsync();
    }

    public async Task<bool> MarkPaidAsync(long orderCode, long amount, string? paymentLinkId)
    {
        await using var connection = Connection();
        await connection.OpenAsync();
        await using var transaction = (SqlTransaction)await connection.BeginTransactionAsync();
        var now = timeProvider.GetUtcNow().UtcDateTime;
        IncidentPaymentOrder? order;
        await using (var lookup = new SqlCommand("""
            SELECT payos_order_code, incident_id, student_id, amount, status,
                payment_link_id, checkout_url, qr_payload, created_at, paid_at
            FROM dbo.INCIDENT_PAYMENT_ORDER WITH (UPDLOCK, HOLDLOCK)
            WHERE payos_order_code=@orderCode
            """, connection, transaction))
        {
            lookup.Parameters.AddWithValue("@orderCode", orderCode);
            await using var reader = await lookup.ExecuteReaderAsync();
            order = await reader.ReadAsync() ? Read(reader) : null;
        }
        if (order is null || order.Amount != amount ||
            string.IsNullOrWhiteSpace(order.PaymentLinkId) || order.PaymentLinkId != paymentLinkId)
            return false;
        if (order.Status == "PAID") return true;
        if (order.Status != "PENDING") return false;

        await using (var incident = new SqlCommand("""
            UPDATE dbo.ASSET_INCIDENT
            SET compensation_paid_at=@now, payos_verified_at=@now
            WHERE incident_id=@incidentId AND fault_source='STUDENT'
              AND review_status='CONFIRMED' AND payos_verified_at IS NULL
              AND compensation_amount=@amount
            """, connection, transaction))
        {
            incident.Parameters.AddWithValue("@incidentId", order.IncidentId);
            incident.Parameters.AddWithValue("@amount", amount);
            incident.Parameters.AddWithValue("@now", now);
            if (await incident.ExecuteNonQueryAsync() != 1) return false;
        }
        await using (var paid = new SqlCommand("""
            UPDATE dbo.INCIDENT_PAYMENT_ORDER
            SET status='PAID', paid_at=@now, updated_at=@now,
                payment_link_id=COALESCE(payment_link_id,@paymentLinkId)
            WHERE payos_order_code=@orderCode
            """, connection, transaction))
        {
            paid.Parameters.AddWithValue("@orderCode", orderCode);
            paid.Parameters.AddWithValue("@paymentLinkId", (object?)paymentLinkId ?? DBNull.Value);
            paid.Parameters.AddWithValue("@now", now);
            await paid.ExecuteNonQueryAsync();
        }
        await transaction.CommitAsync();
        return true;
    }
}
