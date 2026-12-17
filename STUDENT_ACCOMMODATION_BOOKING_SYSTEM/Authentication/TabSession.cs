using Microsoft.AspNetCore.Authentication.Cookies;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Authentication;

// A tab's URL selects its cookie path; the URL itself never grants access.
public static class TabSession
{
    public const string RoutePrefix = "/tabs";
    public const string ClaimType = "sabs:tab";

    public static string? Id(HttpContext context) => context.Items[typeof(TabSession)] as string;

    public static string ScopeUrl(HttpContext context, string url)
    {
        if (!url.StartsWith('/') || url.StartsWith("//") || url.StartsWith("/\\") ||
            !context.Request.PathBase.HasValue ||
            url == context.Request.PathBase.Value ||
            url.StartsWith(context.Request.PathBase.Value + "/", StringComparison.Ordinal) ||
            url.StartsWith(context.Request.PathBase.Value + "?", StringComparison.Ordinal))
            return url;

        return context.Request.PathBase + url;
    }

    public static string EntryUrl(HttpContext context)
        => ApplicationPathBase(context) + "/login";

    public static string ApplicationPathBase(HttpContext context)
    {
        var id = Id(context);
        var pathBase = context.Request.PathBase.Value ?? "";
        if (id is not null) pathBase = pathBase[..^(RoutePrefix.Length + 1 + id.Length)];
        return pathBase;
    }

    public static string? ReturnUrl(HttpContext context, string? url)
    {
        if (string.IsNullOrEmpty(url) || !url.StartsWith('/') ||
            url.StartsWith("//") || url.StartsWith("/\\")) return null;
        if (url.StartsWith(context.Request.PathBase + "/", StringComparison.Ordinal)) return url;
        // A return URL must not switch this tab into another tab's session.
        if (url.StartsWith(RoutePrefix + "/", StringComparison.Ordinal)) return null;
        return ScopeUrl(context, url);
    }

    public static void ConfigureCookie(CookieAuthenticationOptions options)
    {
        options.LoginPath = "/login";
        options.AccessDeniedPath = "/access-denied";
        options.Cookie.Name = "SABS.TabAuth";
        options.Cookie.Path = null; // Use the request PathBase, including the tab ID.
        options.Cookie.HttpOnly = true;
        options.Cookie.SameSite = SameSiteMode.Lax;
        options.Cookie.SecurePolicy = CookieSecurePolicy.SameAsRequest;
        options.ExpireTimeSpan = TimeSpan.FromHours(8);
        options.SlidingExpiration = true;
        options.Events.OnValidatePrincipal = context =>
        {
            if (Id(context.HttpContext) is not { } tabId ||
                context.Principal?.FindFirst(ClaimType)?.Value != tabId)
                context.RejectPrincipal();
            return Task.CompletedTask;
        };
        options.Events.OnRedirectToLogin = context =>
        {
            if (IsApi(context.Request.Path)) context.Response.StatusCode = StatusCodes.Status401Unauthorized;
            else context.Response.Redirect(context.RedirectUri);
            return Task.CompletedTask;
        };
        options.Events.OnRedirectToAccessDenied = context =>
        {
            if (IsApi(context.Request.Path)) context.Response.StatusCode = StatusCodes.Status403Forbidden;
            else context.Response.Redirect(context.RedirectUri);
            return Task.CompletedTask;
        };
    }

    public static bool IsApi(PathString path) =>
        path.StartsWithSegments("/api") || path.StartsWithSegments("/hubs");
}
