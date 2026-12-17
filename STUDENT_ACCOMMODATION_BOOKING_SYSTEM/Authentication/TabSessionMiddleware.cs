using System.Net;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Authentication;

public sealed class TabSessionMiddleware(RequestDelegate next)
{
    public async Task InvokeAsync(HttpContext context)
    {
        var request = context.Request;
        if (request.Path.StartsWithSegments(TabSession.RoutePrefix, out var remaining))
        {
            var parts = remaining.Value?.Split('/', 3);
            if (parts is not { Length: >= 2 } || parts[1].Length != 32 ||
                !Guid.TryParseExact(parts[1], "N", out _))
            {
                context.Response.StatusCode = StatusCodes.Status404NotFound;
                return;
            }

            var originalPath = request.Path;
            var originalBase = request.PathBase;
            context.Items[typeof(TabSession)] = parts[1];
            request.PathBase = originalBase.Add(new PathString($"{TabSession.RoutePrefix}/{parts[1]}"));
            request.Path = new PathString(parts.Length == 3 ? "/" + parts[2] : "/");
            if (!Path.HasExtension(request.Path.Value)) context.Response.Headers.CacheControl = "no-store";
            try { await next(context); }
            finally
            {
                request.Path = originalPath;
                request.PathBase = originalBase;
            }
            return;
        }

        // APIs (including the public payOS webhook) and static files keep their URLs.
        if (TabSession.IsApi(request.Path) || Path.HasExtension(request.Path.Value))
        {
            await next(context);
            return;
        }

        if (HttpMethods.IsGet(request.Method) || HttpMethods.IsHead(request.Method))
        {
            context.Response.Headers.CacheControl = "no-store";
            context.Response.ContentType = "text/html; charset=utf-8";
            if (HttpMethods.IsHead(request.Method)) return;

            // sessionStorage selects the session for THIS tab before authentication.
            // A fresh tab receives its own ID, even with another tab's cookies present.
            var appBase = WebUtility.HtmlEncode(request.PathBase.Value ?? "");
            var destination = WebUtility.HtmlEncode($"{request.Path}{request.QueryString}");
            await context.Response.WriteAsync($"""
                <!DOCTYPE html>
                <html lang="vi"><head><meta charset="utf-8" />
                <title>Đang mở ứng dụng</title>
                <script src="{appBase}/js/tab-session.js?v=2" data-tab-entry="true"
                        data-tab-session="{Guid.NewGuid():N}" data-app-base="{appBase}"
                        data-tab-path="{destination}"></script>
                </head><body><p>Đang mở ứng dụng…</p>
                <noscript>Vui lòng bật JavaScript để đăng nhập riêng theo từng tab.</noscript>
                </body></html>
                """);
            return;
        }

        context.Response.StatusCode = StatusCodes.Status400BadRequest;
        await context.Response.WriteAsync("Phiên của tab không hợp lệ. Vui lòng tải lại trang đăng nhập.");
    }
}
