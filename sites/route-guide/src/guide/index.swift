import Swiftlets

@main
struct Guide: GuidePage {
    let title = "How routes work · Swiftlets route guide"

    var body: some HTMLElement {
        Masthead()
        Main {
            H1("How routes work")
            P("A request for this page goes to /guide/. Here’s how Swiftlets finds it.")
            Article {
                H2("01   Start in src/")
                P("This page lives in src/guide/index.swift. The home page lives in src/index.swift. A trailing slash always asks for a folder’s index.")
                H2("02   Pick one layout")
                P("For /about, Swiftlets tries the page first, then the folder index. Choose src/about/index.swift if you also need /about/team. A binary named about and a directory named about cannot share the same location.")
                H2("03   Share the header")
                P("Both pages use Masthead() from src/shared/Guide.swift. Swiftlets compiles shared files into the pages that use that folder. Put public assets such as guide.css in web/.")
                H2("04   Build and serve")
                P("Run swiftlets build from the site folder, then swiftlets serve. Rebuild after editing Swift. The server runs the matching executable for each request.")
            }
            Examples()
        }
    }
}
