import Swiftlets

protocol GuidePage: SwiftletMain {}

extension GuidePage {
    var stylesheets: [String] { ["/guide.css"] }
    var meta: [String: String] { ["viewport": "width=device-width, initial-scale=1"] }
}

struct Masthead: HTMLComponent {
    var body: some HTMLElement {
        Header {
            A(href: "/", "Swiftlets / Route guide")
            A(href: "/guide/", "How routes work →")
        }
    }
}

struct Examples: HTMLComponent {
    var body: some HTMLElement {
        Nav {
            Span("Try a path")
            for path in ["/", "/about", "/guide/", "/posts/first"] {
                A(href: "/?path=\(path)", path)
            }
        }
    }
}
