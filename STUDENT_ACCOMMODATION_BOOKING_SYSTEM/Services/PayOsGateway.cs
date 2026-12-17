using PayOS;
using PayOS.Models.V2.PaymentRequests;
using PayOS.Models.Webhooks;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Authentication;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Services;

public sealed class PayOsGateway(IConfiguration configuration, IHttpContextAccessor httpContextAccessor)
{
    private static string BankDescription(long orderCode)
    {
        const string digits = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ";
        Span<char> encoded = stackalloc char[7];
        for (var index = encoded.Length - 1; index >= 0; index--)
        {
            encoded[index] = digits[(int)(orderCode % 36)];
            orderCode /= 36;
        }
        if (orderCode != 0) throw new InvalidOperationException("Mã đơn payOS vượt giới hạn nội dung chuyển khoản.");
        return "TB" + new string(encoded);
    }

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
        var tabId = httpContextAccessor.HttpContext is { } context ? TabSession.Id(context) : null;
        var sessionPath = tabId is null ? "" : $"{TabSession.RoutePrefix}/{tabId}";
        var returnUrl = $"{PublicBaseUrl}{sessionPath}/student/compensation/{incidentId}/payment-return";
        using var client = Client();
        return await client.PaymentRequests.CreateAsync(new CreatePaymentLinkRequest
        {
            OrderCode = orderCode,
            Amount = amount,
            Description = BankDescription(orderCode), // unique within the 9-character bank transfer limit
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
