import ArgumentParser
import Foundation

struct Build: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Build pages in the current site")

    @Argument(help: "Route relative to src, for example docs/index")
    var target: String?

    @Flag(help: "Optimize the compiled pages")
    var release = false

    @Flag(help: "Clean generated routes before rebuilding")
    var clean = false

    @Flag(help: "Show verbose output")
    var verbose = false

    mutating func run() throws {
        var arguments = [FileManager.default.currentDirectoryPath]
        if let target { arguments += ["--target", target] }
        if release { arguments.append("--release") }
        if clean { arguments += ["--clean", "--force"] }
        if verbose { arguments.append("--verbose") }
        try Installation.replaceProcess(
            with: Installation.resources.appendingPathComponent("build-site"), arguments: arguments
        )
    }
}
