# Shared stylesheets for Swiftlets pages

**Approved and implemented.** The Route Guide previously put its stylesheet link in the visible header component. Removing that component also removed the page styling.

Add a `stylesheets: [String]` requirement to `HTMLHeader`, with an empty default. A page can declare it beside `title` and `meta`, or inherit it from a site protocol. The Route Guide could share its stylesheet across both pages with this addition to its existing extension.

```swift
extension GuidePage {
    var stylesheets: [String] { ["/guide.css"] }
}
```

When Swiftlets creates the HTML document, emit one stylesheet link per entry after the metadata in the head. Preserve order and escape attribute values using `LinkElement`. A page override replaces the list. Use developer-supplied URLs. Leave custom `ResponseBuilder` output and pages with an empty list unchanged.

**Acceptance.** Remove the link from Masthead in the test site. Check both routes have exactly one link in the head and none in the body. Verify order on the showcase page that already declares two stylesheets, attribute escaping, page overrides and unchanged Hello World output.

**Decision.** A list of URLs covers the current sites. Defer arbitrary head markup until a site needs it.
