using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.AspNetCore.Mvc.ViewFeatures;
using Microsoft.AspNetCore.Razor.TagHelpers;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Authentication;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.TagHelpers;

[HtmlTargetElement("a", Attributes = "href")]
[HtmlTargetElement("form", Attributes = "action")]
[HtmlTargetElement("button", Attributes = "formaction")]
[HtmlTargetElement("input", Attributes = "formaction")]
public sealed class TabSessionUrlTagHelper : TagHelper
{
    [ViewContext, HtmlAttributeNotBound]
    public ViewContext ViewContext { get; set; } = null!;

    [HtmlAttributeName("asp-new-tab-session")]
    public bool NewTabSession { get; set; }

    // Run after MVC URL and form tag helpers have generated their attributes.
    public override int Order => int.MaxValue;

    public override void Process(TagHelperContext context, TagHelperOutput output)
    {
        var httpContext = ViewContext.HttpContext;
        foreach (var name in new[] { "href", "action", "formaction" })
        {
            if (!output.Attributes.TryGetAttribute(name, out var attribute)) continue;
            var url = NewTabSession ? TabSession.EntryUrl(httpContext)
                : TabSession.ScopeUrl(httpContext, attribute.Value.ToString() ?? "");
            output.Attributes.SetAttribute(name, url);
        }
    }
}
