import XCTest
import Swiftlets

final class ComponentTests: XCTestCase {
    private struct SiteHeader: HTMLComponent {
        var body: some HTMLElement {
            Header { H1("News & notes") }
        }
    }

    private struct SiteFooter: Component {
        var body: some HTMLElement {
            Footer { P("End") }
        }
    }

    private struct AboutPage: SwiftletMain {
        let title = "About"

        var body: some HTMLElement {
            SiteHeader()
            Main {
                H1("About us")
                P("Meet the team.")
            }
            SiteFooter()
        }
    }

    func testPageSiblingsRenderInOrderWithoutWrappers() {
        XCTAssertEqual(AboutPage().body.render(),
                       "<header><h1>News &amp; notes</h1></header>" +
                       "<main><h1>About us</h1><p>Meet the team.</p></main>" +
                       "<footer><p>End</p></footer>")
    }

    func testNestedComponentsAndExplicitBody() {
        struct Banner: HTMLComponent {
            var body: some HTMLElement {
                Div { SiteHeader() }
                P("<Hello>")
            }
        }
        let direct = Main { Banner() }
        let explicit = Main { Banner().body }
        XCTAssertEqual(direct.render(), explicit.render())
        XCTAssertEqual(direct.render(),
                       "<main><div><header><h1>News &amp; notes</h1></header></div><p>&lt;Hello&gt;</p></main>")
    }

    func testConditionalWithAndWithoutElse() {
        func render(_ show: Bool) -> String {
            Main {
                if show { P("Note") }
                if show {
                    SiteHeader()
                } else {
                    P("Hidden")
                }
            }.render()
        }
        XCTAssertEqual(render(true), "<main><p>Note</p><header><h1>News &amp; notes</h1></header></main>")
        XCTAssertEqual(render(false), "<main><p>Hidden</p></main>")
        XCTAssertEqual(Main { if false { P("Note") } }.render(), "<main></main>")
    }

    func testLoopOfComponents() {
        struct Item: HTMLComponent {
            let name: String
            var body: some HTMLElement { LI(name) }
        }
        func render(_ names: [String]) -> String {
            UL {
                for name in names { Item(name: name) }
            }.render()
        }
        XCTAssertEqual(render([]), "<ul></ul>")
        XCTAssertEqual(render(["A", "B"]), "<ul><li>A</li><li>B</li></ul>")
    }

    func testElementComponentKeepsItsTagAndClass() {
        struct Panel: HTMLElement, HTMLComponent {
            var attributes = HTMLAttributes()
            var body: some HTMLElement { P("in") }

            func render() -> String {
                "<section\(attributes.render())>\(body.render())</section>"
            }
        }
        var panel = Panel()
        panel.attributes.classes.insert("notice")
        XCTAssertEqual(Main { panel }.render(), #"<main><section class="notice"><p>in</p></section></main>"#)
    }

    func testImplicitResponseWithIfElse() {
        struct LoginPage: SwiftletMain {
            let title = "Login"
            var loggedIn = false
            var body: ResponseBuilder {
                if loggedIn {
                    ResponseBuilder { P("Hi") }
                } else {
                    ResponseBuilder { P("No") }.status(401)
                }
            }
        }
        var page = LoginPage()
        XCTAssertEqual(page.body.buildResponse(with: page).status, 401)
        XCTAssertEqual(page.body.buildResponse(with: page).body, "<p>No</p>")
        page.loggedIn = true
        XCTAssertEqual(page.body.buildResponse(with: page).status, 200)
        XCTAssertEqual(page.body.buildResponse(with: page).body, "<p>Hi</p>")
    }

    func testImplicitResponseWithSwitch() {
        struct ResultPage: SwiftletMain {
            let title = "Result"
            var code = 200
            var body: ResponseBuilder {
                switch code {
                case 200: ResponseBuilder { P("OK") }
                case 404: ResponseBuilder { P("Missing") }.status(404)
                default: ResponseBuilder { P("Error") }.status(500)
                }
            }
        }
        var page = ResultPage()
        for (code, message) in [(200, "OK"), (404, "Missing"), (500, "Error")] {
            page.code = code
            let response = page.body.buildResponse(with: page)
            XCTAssertEqual(response.status, code)
            XCTAssertEqual(response.body, "<p>\(message)</p>")
        }
    }

    func testResponseBuilderWithAndWithoutReturn() {
        struct Implicit: SwiftletMain {
            let title = "Implicit"
            var body: ResponseBuilder {
                ResponseBuilder { SiteHeader() }.status(201).header("X-Test", value: "ok")
            }
        }
        struct Explicit: SwiftletMain {
            let title = "Explicit"
            var body: ResponseBuilder {
                return ResponseBuilder { SiteHeader().body }.status(201).header("X-Test", value: "ok")
            }
        }
        for response in [Implicit().body.buildResponse(with: Implicit()),
                         Explicit().body.buildResponse(with: Explicit())] {
            XCTAssertEqual(response.status, 201)
            XCTAssertEqual(response.headers["X-Test"], "ok")
            XCTAssertEqual(response.body, "<header><h1>News &amp; notes</h1></header>")
        }
    }
}
