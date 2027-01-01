import ArgumentParser
import Foundation

struct New: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Create a new Swiftlets site")

    @Argument(help: "Directory for the new site")
    var name: String

    @Option(help: "Starter template")
    var template = "blank"

    @Flag(help: "Skip Git initialization")
    var skipGit = false

    mutating func run() throws {
        guard template == "blank" else { throw ValidationError("Unknown template '\(template)'. Use blank.") }
        let site = URL(fileURLWithPath: name, isDirectory: true).standardizedFileURL
        guard !FileManager.default.fileExists(atPath: site.path) else {
            throw ValidationError("Directory '\(name)' already exists.")
        }
        try Starter.create(at: site, force: false)
        if !skipGit {
            let git = Process()
            git.executableURL = URL(fileURLWithPath: "/usr/bin/env")
            git.arguments = ["git", "init"]
            git.currentDirectoryURL = site
            try git.run()
            git.waitUntilExit()
            guard git.terminationStatus == 0 else {
                throw ValidationError("Site created but git init failed.")
            }
        }
        print("Created \(site.path). In that directory run swiftlets build, then swiftlets serve.")
    }
}
