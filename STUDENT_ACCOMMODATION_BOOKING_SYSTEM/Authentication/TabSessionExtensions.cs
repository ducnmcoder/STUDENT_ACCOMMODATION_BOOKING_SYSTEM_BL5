using Microsoft.AspNetCore.Antiforgery;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Mvc;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Authentication;

public static class TabSessionExtensions
{
    public static IServiceCollection AddTabSessions(this IServiceCollection services)
    {
        services.AddHttpContextAccessor();
        services.Configure<AntiforgeryOptions>(options =>
            options.Cookie = Cookie("SABS.TabAntiforgery", SameSiteMode.Strict));
        services.Configure<CookieTempDataProviderOptions>(options =>
            options.Cookie = Cookie("SABS.TabTempData", SameSiteMode.Lax));
        return services;
    }

    private static RequestPathBaseCookieBuilder Cookie(string name, SameSiteMode sameSite) => new()
    {
        Name = name,
        HttpOnly = true,
        IsEssential = true,
        SameSite = sameSite,
        SecurePolicy = CookieSecurePolicy.SameAsRequest
    };
}
