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
}
