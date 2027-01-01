import XCTest
import Swiftlets

final class HTMLHeaderTests: XCTestCase {
    private struct Page: HTMLHeader {
        var title = "My Website"
        var meta: [String: String] = [:]
    }

    func testEscapesTitleAsText() {
        let page = Page(title: "A & B</title><script>alert(1)</script>")
        let html = P("Hello").buildResponse(with: page).body
        XCTAssertTrue(html.contains("<title>A &amp; B&lt;/title&gt;&lt;script&gt;alert(1)&lt;/script&gt;</title>"))
    }

    func testEscapesMetaNameAsAttribute() {
        let page = Page(meta: [#"q" data-extra="x"#: "ok"])
        let html = P("Hello").buildResponse(with: page).body
        XCTAssertTrue(html.contains(#"<meta name="q&quot; data-extra=&quot;x" content="ok">"#))
    }

    func testEscapesMetaValueAsAttribute() {
        let page = Page(meta: ["description": #""><script>&"#])
        let html = P("Hello").buildResponse(with: page).body
        XCTAssertTrue(html.contains(#"<meta name="description" content="&quot;&gt;&lt;script&gt;&amp;">"#))
    }

    func testEmptyStylesheetsPreserveStarterDocument() {
        let html = HTMLBuilder.buildBlock(H1("Hello, World!"), P("Welcome to my website."))
            .buildResponse(with: Page()).body
        XCTAssertEqual(html, [
            "<!DOCTYPE html>", "<html>", "<head>", "    <meta charset=\"UTF-8\">",
            "    <title>My Website</title>", "    ", "</head>", "<body>",
            "    <h1>Hello, World!</h1><p>Welcome to my website.</p>", "</body>", "</html>"
        ].joined(separator: "\n"))
    }

    func testStylesheetOrderAndEscaping() {
        struct Styled: HTMLHeader {
            let title = "Test"
            let meta = ["description": "Example"]
            let stylesheets = ["/base.css", #"/page.css?q=a&b="x""#]
        }
        let html = P("Hi").buildResponse(with: Styled()).body
        XCTAssertTrue(html.contains("""
            <meta name="description" content="Example">
                <link rel="stylesheet" href="/base.css">
                <link rel="stylesheet" href="/page.css?q=a&amp;b=&quot;x&quot;">
            </head>
            """))
    }

    func testSharedStylesheetsAndPageOverride() {
        let shared = P("Hi").buildResponse(with: SharedPage()).body
        XCTAssertTrue(shared.contains(#"<link rel="stylesheet" href="/shared.css">"#))
        let custom = P("Hi").buildResponse(with: CustomPage()).body
        XCTAssertFalse(custom.contains("/shared.css"))
        XCTAssertTrue(custom.contains(#"<link rel="stylesheet" href="/custom.css">"#))
    }

    func testResponseBuilderSuppliesItsOwnDocument() {
        let response = ResponseBuilder { P("Hi") }.buildResponse(with: SharedPage())
        XCTAssertEqual(response.body, "<p>Hi</p>")
    }
}

private protocol StyledPage: HTMLHeader {}

private extension StyledPage {
    var stylesheets: [String] { ["/shared.css"] }
}

private struct SharedPage: StyledPage {
    let title = "Shared"
}

private struct CustomPage: StyledPage {
    let title = "Custom"
    let stylesheets = ["/custom.css"]
}
