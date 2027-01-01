import Foundation
import Swiftlets

@main
struct RouteGuide: GuidePage {
    @Query("path") var path: String?
    let title = "Find your page · Swiftlets route guide"

    var body: some HTMLElement {
        Masthead()
        Main {
            H1("Where does this page go?")
            P("Enter a URL path to find the Swift file to create.")
            Form(action: "/", method: "GET") {
                Label("URL path", for: "path")
                Div {
                    Input(name: "path", value: path ?? "/guide/").id("path")
                    Button("Find page →", type: "submit")
                }
            }
            Examples()
            Lookup(path: path ?? "/guide/")
        }
    }
}

struct Lookup: HTMLComponent {
    let path: String

    var body: some HTMLElement {
        Section {
            if let files = candidates {
                H2(files.count == 1 ? "Create this file" : "Choose one layout")
                for file in files {
                    Code(file)
                }
                if files.count > 1 {
                    P("Use the first for a single page. Choose the folder layout if you plan to add child pages.")
                }
                P("Run swiftlets build, then refresh the page in your browser.")
            } else {
                H2("Check the path")
                P("Start with / and use letters, numbers, hyphens or underscores. The shared folder is reserved for components.")
            }
        }
    }

    // Show conventional page names only. Never read files from the supplied path.
    private var candidates: [String]? {
        let base = path.prefix { $0 != "?" && $0 != "#" }
        guard base.first == "/", base.count <= 200 else { return nil }
        let parts = base.split(separator: "/")
        guard parts.allSatisfy({ part in
            part != "shared" && part.allSatisfy { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }
        }) else { return nil }
        guard !parts.isEmpty else { return ["src/index.swift"] }
        let stem = "src/" + parts.joined(separator: "/")
        let folder = stem + "/index.swift"
        if base.last == "/" { return [folder] }
        // Components.swift is a legacy shared file at any depth.
        if parts.last == "Components" { return [folder] }
        return [stem + ".swift", folder]
    }
}
