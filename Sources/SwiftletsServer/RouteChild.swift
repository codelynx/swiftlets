import Foundation

#if os(Linux)
import RouteLauncher

/// Only the route worker calls waitpid. Its cached status prevents a second wait.
final class RouteChild {
    private let configuration: Process
    private(set) var processIdentifier: pid_t = 0
    private(set) var terminationStatus: Int32 = -1

    init(_ configuration: Process) {
        self.configuration = configuration
    }

    func launch(input: Pipe, output: Pipe, errors: Pipe) throws {
        guard let path = configuration.executableURL?.path,
              let directory = configuration.currentDirectoryURL?.path,
              let environment = configuration.environment else { throw POSIXError(.EINVAL) }
        var strings = environment.map { strdup($0.key + "=" + $0.value) }
        defer { for value in strings { free(value) } }
        guard !strings.contains(nil) else { throw POSIXError(.ENOMEM) }
        strings.append(nil)
        let pid = route_launch(path, directory, strings, input.fileHandleForReading.fileDescriptor,
                               output.fileHandleForWriting.fileDescriptor, errors.fileHandleForWriting.fileDescriptor)
        guard pid > 0 else { throw POSIXError(POSIXErrorCode(rawValue: errno) ?? .EIO) }
        processIdentifier = pid
        try? input.fileHandleForReading.close()
        try? output.fileHandleForWriting.close()
        try? errors.fileHandleForWriting.close()
    }

    var isRunning: Bool {
        if terminationStatus == -1 { terminationStatus = route_wait(processIdentifier, 0) }
        return terminationStatus == -1
    }

    func waitUntilExit() {
        if terminationStatus == -1 { terminationStatus = route_wait(processIdentifier, 1) }
    }
}
#else
typealias RouteChild = Process

extension Process {
    func launch(input: Pipe, output: Pipe, errors: Pipe) throws {
        standardInput = input
        standardOutput = output
        standardError = errors
        try run()
    }
}
#endif
