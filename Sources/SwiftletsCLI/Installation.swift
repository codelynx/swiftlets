import ArgumentParser
import Foundation
#if os(Linux)
import Glibc
#else
import Darwin
#endif

enum Installation {
    static let directory = Bundle.main.executableURL!.resolvingSymlinksInPath().deletingLastPathComponent()

    // SwiftPM can use either .build/<triple>/debug or .build/out/Products/Debug.
    // Only use a checkout when the executable is in its actual product directory.
    static var packageBuild: URL? {
        if FileManager.default.fileExists(atPath: directory.appendingPathComponent("build-site").path) {
            return nil
        }
        var candidate = directory.deletingLastPathComponent()
        for _ in 0..<3 {
            if candidate.lastPathComponent == ".build" {
                let product = candidate.appendingPathComponent(directory.lastPathComponent.lowercased())
                if product.resolvingSymlinksInPath().path == directory.path { return candidate }
            }
            candidate.deleteLastPathComponent()
        }
        return nil
    }

    static var resources: URL { packageBuild?.deletingLastPathComponent() ?? directory }

    // Keep the CLI's PID, standard streams and signal handling for the real tool.
    static func replaceProcess(with executable: URL, arguments: [String], quiet: Bool = false) throws -> Never {
        guard FileManager.default.isExecutableFile(atPath: executable.path) else {
            throw ValidationError("Missing executable at \(executable.path). Reinstall the complete Swiftlets folder.")
        }
        var argv = ([executable.path] + arguments).map { strdup($0) }
        argv.append(nil)
        defer { argv.forEach { free($0) } }
        if quiet {
            let fd = open("/dev/null", O_WRONLY)
            guard fd >= 0 else { throw POSIXError(.EIO) }
            defer { close(fd) }
            guard dup2(fd, STDOUT_FILENO) >= 0, dup2(fd, STDERR_FILENO) >= 0 else {
                throw POSIXError(.EIO)
            }
        }
        _ = argv.withUnsafeMutableBufferPointer { execv(executable.path, $0.baseAddress!) }
        throw ValidationError("Cannot execute \(executable.path): \(String(cString: strerror(errno)))")
    }
}
