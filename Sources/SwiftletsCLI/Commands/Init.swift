import ArgumentParser
import Foundation

struct Init: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Initialize Swiftlets in the current directory")

    @Flag(help: "Replace existing starter files")
    var force = false

    mutating func run() throws {
        try Starter.create(at: URL(fileURLWithPath: FileManager.default.currentDirectoryPath), force: force)
    }
}
