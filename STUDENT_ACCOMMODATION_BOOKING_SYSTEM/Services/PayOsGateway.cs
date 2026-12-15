using PayOS;
using PayOS.Models.V2.PaymentRequests;
using PayOS.Models.Webhooks;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Services;

public sealed class PayOsGateway(IConfiguration configuration)
{
    private static string? FirstNonBlank(string? first, string? second) =>
        !string.IsNullOrWhiteSpace(first) ? first : second;
    private string? ClientId => FirstNonBlank(configuration["PayOS:ClientId"], configuration["PAYOS_CLIENT_ID"]);
    private string? ApiKey => FirstNonBlank(configuration["PayOS:ApiKey"], configuration["PAYOS_API_KEY"]);
    private string? ChecksumKey => FirstNonBlank(configuration["PayOS:ChecksumKey"], configuration["PAYOS_CHECKSUM_KEY"]);
    public string? PublicBaseUrl => FirstNonBlank(configuration["PayOS:PublicBaseUrl"],
        configuration["PAYOS_PUBLIC_BASE_URL"])?.TrimEnd('/');

    public bool IsConfigured =>
        !string.IsNullOrWhiteSpace(ClientId) && !string.IsNullOrWhiteSpace(ApiKey) &&
        !string.IsNullOrWhiteSpace(ChecksumKey) &&
        Uri.TryCreate(PublicBaseUrl, UriKind.Absolute, out var url) &&
        (url.Scheme == Uri.UriSchemeHttps ||
         (url.IsLoopback && url.Scheme == Uri.UriSchemeHttp));

    private PayOSClient Client()
    {
        if (!IsConfigured)
            throw new InvalidOperationException("Chưa cấu hình khóa payOS và PayOS:PublicBaseUrl.");
        return new PayOSClient(new PayOSOptions
        {
            ClientId = ClientId!, ApiKey = ApiKey!, ChecksumKey = ChecksumKey!
        });
    }

    public async Task<CreatePaymentLinkResponse> CreateAsync(long orderCode, long amount, long incidentId)
    {
        var returnUrl = $"{PublicBaseUrl}/student/compensation/{incidentId}/payment-return";
        using var client = Client();
        return await client.PaymentRequests.CreateAsync(new CreatePaymentLinkRequest
        {
            OrderCode = orderCode,
            Amount = amount,
            Description = $"TB{orderCode % 10_000_000:D7}", // bank transfer content <= 9 characters
            ReturnUrl = returnUrl,
            CancelUrl = returnUrl
        });
    }

    public async Task<PaymentLink> GetAsync(long orderCode)
    {
        using var client = Client();
        return await client.PaymentRequests.GetAsync(orderCode);
    }

    public async Task<WebhookData> VerifyWebhookAsync(string rawBody)
    {
        using var client = Client();
        return await client.Webhooks.VerifyAsync(rawBody);
    }
}
