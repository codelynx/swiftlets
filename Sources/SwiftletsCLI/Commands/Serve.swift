import ArgumentParser
import Foundation

struct Serve: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Start the Swiftlets development server"
    )

    @Argument(help: "Path to the site directory (default: current directory)")
    var path: String?

    @Option(name: .shortAndLong, help: "Port to listen on")
    var port: Int = 8080

    @Option(name: .shortAndLong, help: "Host to bind to")
    var host: String = "127.0.0.1"

    @Flag(name: .long, help: "Use the release server when running from a SwiftPM build")
    var release: Bool = false

    @Flag(name: .long, help: "Suppress server output")
    var quiet: Bool = false

    @Flag(name: .long, help: "Enable debug logging")
    var debug: Bool = false

    mutating func run() throws {
        let site = URL(fileURLWithPath: path ?? FileManager.default.currentDirectoryPath)
        var directory = Installation.directory
        if release, let build = Installation.packageBuild {
            directory = build.appendingPathComponent("release")
        }
        var arguments = [site.path, "--port", String(port), "--host", host]
        if debug { arguments.append("--debug") }
        try Installation.replaceProcess(
            with: directory.appendingPathComponent("swiftlets-server"), arguments: arguments, quiet: quiet
        )
    }
}
