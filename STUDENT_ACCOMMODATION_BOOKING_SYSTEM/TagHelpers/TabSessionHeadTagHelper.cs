using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.AspNetCore.Mvc.ViewFeatures;
using Microsoft.AspNetCore.Razor.TagHelpers;
using STUDENT_ACCOMMODATION_BOOKING_SYSTEM.Authentication;

namespace STUDENT_ACCOMMODATION_BOOKING_SYSTEM.TagHelpers;

[HtmlTargetElement("head")]
public sealed class TabSessionHeadTagHelper : TagHelper
{
    [ViewContext, HtmlAttributeNotBound]
    public ViewContext ViewContext { get; set; } = null!;

    public override void Process(TagHelperContext context, TagHelperOutput output)
    {
        var httpContext = ViewContext.HttpContext;
        var id = TabSession.Id(httpContext);
        if (id is null) return;

        // Run before page scripts or forms can act using a copied tab's URL.
        var script = new TagBuilder("script");
        script.Attributes["src"] = TabSession.ApplicationPathBase(httpContext) + "/js/tab-session.js?v=2";
        script.Attributes["data-tab-session"] = id;
        script.Attributes["data-app-base"] = TabSession.ApplicationPathBase(httpContext);
        script.Attributes["data-tab-path"] = httpContext.Request.Path + httpContext.Request.QueryString;
        output.PreContent.AppendHtml(script);
    }
}
