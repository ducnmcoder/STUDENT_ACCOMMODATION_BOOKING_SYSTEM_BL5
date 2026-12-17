using System.Net;
using System.Security.Claims;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Antiforgery;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.Hosting.Server;
using Microsoft.AspNetCore.Hosting.Server.Features;
using Microsoft.AspNetCore.Mvc;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Authentication;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Controllers;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Data;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Models;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Models.Facilities;

// HTTP smoke test with one browser cookie jar and the production auth middleware,
// account/logout controller, tag helpers and Razor views. No database or payOS calls.
var sourceRoot = new DirectoryInfo(Directory.GetCurrentDirectory());
while (sourceRoot is not null && !Directory.Exists(Path.Combine(sourceRoot.FullName, "STUDENT_ACCOMMODATION_BOOKING_SYSTEM", "wwwroot")))
    sourceRoot = sourceRoot.Parent;
if (sourceRoot is null) throw new InvalidOperationException("Run this test from the repository.");
var builder = WebApplication.CreateBuilder(new WebApplicationOptions
{
    ApplicationName = typeof(AccountController).Assembly.GetName().Name,
    EnvironmentName = "Development",
    ContentRootPath = sourceRoot.FullName,
    WebRootPath = Path.Combine(sourceRoot.FullName, "STUDENT_ACCOMMODATION_BOOKING_SYSTEM", "wwwroot")
});
builder.Logging.ClearProviders();
builder.WebHost.UseUrls("http://127.0.0.1:0");
builder.Configuration["ConnectionStrings:AccommodationDb"] = "Server=unused;Database=unused";
builder.Services.AddControllersWithViews(options => options.Filters.Add(new AutoValidateAntiforgeryTokenAttribute()))
    .AddApplicationPart(typeof(SessionTestController).Assembly);
builder.Services.AddDataProtection().UseEphemeralDataProtectionProvider();
builder.Services.AddTabSessions();
builder.Services.AddScoped<AccountRepository>();
builder.Services.AddSingleton(TimeProvider.System);
builder.Services.AddAuthentication(CookieAuthenticationDefaults.AuthenticationScheme).AddCookie(TabSession.ConfigureCookie);
builder.Services.AddAuthorization();
await using var app = builder.Build();
app.UseMiddleware<TabSessionMiddleware>();
app.UseStaticFiles();
app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();
app.MapGet("/api/test/public", () => "public");
await app.StartAsync();
try
{
    var address = app.Services.GetRequiredService<IServer>().Features.Get<IServerAddressesFeature>()!.Addresses.Single();
    var cookies = new CookieContainer();
    using var handler = new HttpClientHandler { CookieContainer = cookies, AllowAutoRedirect = false };
    using var browser = new HttpClient(handler) { BaseAddress = new Uri(address) };

    void Check(bool condition, string message)
    {
        if (!condition) throw new InvalidOperationException(message);
        Console.WriteLine("PASS " + message);
    }

    async Task<string> OpenTab(string path = "/login")
    {
        using var response = await browser.GetAsync(path);
        var html = await response.Content.ReadAsStringAsync();
        var id = Regex.Match(html, "data-tab-session=\"([a-f0-9]{32})\"").Groups[1].Value;
        Check(response.IsSuccessStatusCode && id.Length == 32 && html.Contains("data-tab-entry=\"true\""),
            "opening localhost directly provides automatic tab initialization");
        return "/tabs/" + id;
    }

    async Task<string> Token(string tab)
    {
        using var response = await browser.GetAsync(tab + "/test/token");
        response.EnsureSuccessStatusCode();
        return await response.Content.ReadAsStringAsync();
    }

    async Task<HttpResponseMessage> Post(string path, string token, string? note = null) =>
        await browser.PostAsync(path, new FormUrlEncodedContent(new Dictionary<string, string>
        {
            ["__RequestVerificationToken"] = token, ["note"] = note ?? ""
        }));

    var admin = await OpenTab("/");
    var student = await OpenTab();
    Check(admin != student, "new tabs have different session URLs");
    var loginHtml = await browser.GetStringAsync(admin + "/login");
    Check(loginHtml.Contains($"action=\"{admin}/login\""), "login form keeps its session URL");
    Check(loginHtml.Contains("href=\"/login\" target=\"_blank\""), "new-tab login link starts a fresh session");
    Check(!loginHtml.Contains("asp-new-tab-session"), "new-tab tag helper renders correctly");
    Check(loginHtml.IndexOf("/js/tab-session.js", StringComparison.Ordinal) < loginHtml.IndexOf("<form", StringComparison.Ordinal),
        "tab identity is checked before any login form is available");
    Check((await browser.GetAsync(admin + "/css/site.css")).IsSuccessStatusCode,
        "static resources load under the session URL");

    using var adminLogin = await Post(admin + "/test/sign-in?user=admin&role=ADMIN", await Token(admin));
    using var studentLogin = await Post(student + "/test/sign-in?user=student&role=STUDENT", await Token(student));
    Check(adminLogin.IsSuccessStatusCode && studentLogin.IsSuccessStatusCode, "two accounts can sign in using one cookie jar");
    var authCookies = cookies.GetAllCookies().Cast<Cookie>().Where(c => c.Name == "SABS.TabAuth").ToList();
    Check(authCookies.Count == 2 && authCookies.Select(c => c.Path).ToHashSet().SetEquals([admin, student]),
        "authentication cookies are scoped to their session paths");
    Check(authCookies.All(c => c.HttpOnly), "authentication cookies remain HttpOnly");
    var thirdTab = await OpenTab("/");
    Check(thirdTab != admin && thirdTab != student &&
          (await browser.GetAsync(thirdTab + "/api/test/me")).StatusCode == HttpStatusCode.Unauthorized,
        "opening the same localhost after other logins does not inherit either account");

    var parallel = await Task.WhenAll(Enumerable.Range(0, 12).Select(async i =>
    {
        var tab = i % 2 == 0 ? admin : student;
        var expected = i % 2 == 0 ? "admin:ADMIN" : "student:STUDENT";
        return await browser.GetStringAsync(tab + "/api/test/me") == expected;
    }));
    Check(parallel.All(x => x), "concurrent requests keep the correct account and role");
    Check((await browser.GetAsync(admin + "/api/test/admin")).StatusCode == HttpStatusCode.OK &&
          (await browser.GetAsync(student + "/api/test/admin")).StatusCode == HttpStatusCode.Forbidden,
        "role authorization stays independent and APIs return 403");

    var adminToken = await Token(admin);
    var studentToken = await Token(student);
    using var wrongToken = await Post(student + "/test/note", adminToken, "wrong-tab");
    Check(wrongToken.StatusCode == HttpStatusCode.BadRequest, "a form token from another session is rejected");
    using var noteA = await Post(admin + "/test/note", adminToken, "admin-note");
    using var noteB = await Post(student + "/test/note", studentToken, "student-note");
    Check(noteA.StatusCode == HttpStatusCode.Redirect && noteA.Headers.Location!.OriginalString == admin + "/test/note",
        "POST redirects retain the session path");
    Check(await browser.GetStringAsync(student + "/test/note") == "student-note" &&
          await browser.GetStringAsync(admin + "/test/note") == "admin-note", "TempData messages do not cross sessions");

    foreach (var kind in new[] { "guard", "facilities", "student", "admin" })
    {
        var html = WebUtility.HtmlDecode(await browser.GetStringAsync(student + "/test/render/" + kind));
        var urls = Regex.Matches(html, "(?:href|action)=\"(/[^\"]*)\"").Select(m => m.Groups[1].Value);
        Check(urls.All(url => url == "/login" || url.StartsWith(student + "/")), kind + " links and forms retain their session");
        Check(!html.Contains("&amp;"), kind + " URLs are not double HTML encoded");
    }

    using var rawHandler = new HttpClientHandler { UseCookies = false, AllowAutoRedirect = false };
    using var rawBrowser = new HttpClient(rawHandler) { BaseAddress = browser.BaseAddress };
    rawBrowser.DefaultRequestHeaders.Add("Cookie", "SABS.TabAuth=" + authCookies.Single(c => c.Path == admin).Value);
    Check((await rawBrowser.GetAsync(student + "/api/test/me")).StatusCode == HttpStatusCode.Unauthorized,
        "a ticket bound to another session is rejected");

    var otherSession = await browser.GetStringAsync(student + "/test/return-url?returnUrl=" + Uri.EscapeDataString(admin + "/admin"));
    Check(otherSession == "rejected", "return URLs cannot switch sessions");
    Check(await browser.GetStringAsync("/api/test/public") == "public", "unscoped APIs remain accessible without a tab redirect");
    Check((await browser.GetAsync("/tabs/invalid/login")).StatusCode == HttpStatusCode.NotFound, "invalid session URLs are rejected");

    using var logout = await Post(admin + "/logout", await Token(admin));
    Check(logout.StatusCode == HttpStatusCode.Redirect && logout.Headers.Location!.OriginalString == admin + "/login",
        "logout stays within its session");
    Check((await browser.GetAsync(admin + "/api/test/me")).StatusCode == HttpStatusCode.Unauthorized &&
          await browser.GetStringAsync(student + "/api/test/me") == "student:STUDENT", "logging out one tab leaves the other account signed in");
    using var expiredPage = await browser.GetAsync(admin + "/admin");
    Check(expiredPage.StatusCode == HttpStatusCode.Redirect &&
          expiredPage.Headers.Location!.AbsolutePath == admin + "/login", "an expired page returns to its own login URL");
    Console.WriteLine("All tab-session smoke checks passed.");
}
finally { await app.StopAsync(); }

public sealed class SessionTestController(IAntiforgery antiforgery) : Controller
{
    [HttpGet("test/token")]
    public IActionResult Token() => Content(antiforgery.GetAndStoreTokens(HttpContext).RequestToken!);

    [HttpPost("test/sign-in")]
    public async Task<IActionResult> SignIn(string user, string role)
    {
        var claims = new[]
        {
            new Claim(ClaimTypes.NameIdentifier, user), new Claim(ClaimTypes.Name, user),
            new Claim(ClaimTypes.Role, role), new Claim(TabSession.ClaimType, TabSession.Id(HttpContext)!)
        };
        await HttpContext.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme,
            new ClaimsPrincipal(new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme)));
        return Ok();
    }

    [Authorize, HttpGet("api/test/me")]
    public IActionResult Me() => Content(User.Identity!.Name + ":" + User.FindFirstValue(ClaimTypes.Role));

    [Authorize(Roles = "ADMIN"), HttpGet("api/test/admin")]
    public IActionResult Admin() => Ok();

    [Authorize, HttpPost("test/note")]
    public IActionResult SaveNote(string note)
    {
        TempData["note"] = note;
        return RedirectToAction(nameof(Note));
    }

    [Authorize, HttpGet("test/note")]
    public IActionResult Note() => Content(TempData["note"] as string ?? "");

    [HttpGet("test/return-url")]
    public IActionResult ReturnUrl(string returnUrl) => Content(TabSession.ReturnUrl(HttpContext, returnUrl) ?? "rejected");

    [Authorize, HttpGet("test/render/{kind}")]
    public IActionResult Render(string kind) => kind switch
    {
        "guard" => View("~/Views/SecurityGuard/Bookings.cshtml", new List<GuardBookingViewModel>
        {
            new() { BookingId = 1, StudentName = "Test", StartAt = DateTime.UtcNow.AddHours(1), EndAt = DateTime.UtcNow.AddHours(2) }
        }),
        "facilities" => View("~/Views/Facilities/Index.cshtml", new FacilitiesDashboardViewModel()),
        "admin" => View("~/Views/Admin/ManageRooms.cshtml", new RoomListViewModel()),
        _ => View("~/Views/StudentRooms/MyBookings.cshtml", new MyBookingsViewModel())
    };
}
