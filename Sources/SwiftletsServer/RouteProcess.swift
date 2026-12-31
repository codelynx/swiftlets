import Foundation
import NIO

/// One admitted worker owns the child and all three nonblocking pipe ends.
/// No wait, read, or process launch runs on a NIO event loop.
final class RouteProcess: @unchecked Sendable {
    enum Failure: Error {
        case input, output, timeout, overflow
        case exit(Int32)
    }

    private let process: RouteChild
    private let deadline: NIODeadline
    private var slot: ServerLimits.Slot?
    private var group: pid_t?
    private var launched = false
    private var output = Data()
    private var diagnostics = Data()
    private var truncated = false

    private init(_ process: Process, slot: ServerLimits.Slot) {
        #if os(Linux)
        self.process = RouteChild(process)
        #else
        self.process = process
        #endif
        self.slot = slot
        deadline = slot.deadline
    }

    static func run(
        _ process: Process, request: Data, slot: ServerLimits.Slot, on loop: EventLoop
    ) -> EventLoopFuture<Data> {
        let route = RouteProcess(process, slot: slot)
        let promise = loop.makePromise(of: Data.self)
        Thread.detachNewThread {
            do {
                let data = try route.execute(request)
                route.slot = nil
                promise.succeed(data)
            } catch {
                if !route.launched || !route.process.isRunning { route.slot = nil }
                promise.fail(error)
                route.cleanup()
            }
        }
        return promise.futureResult
    }

    private func execute(_ request: Data) throws -> Data {
        guard deadline > .now() else { throw Failure.timeout }
        let input = Pipe()
        let out = Pipe()
        let err = Pipe()
        try process.launch(input: input, output: out, errors: err)
        launched = true
        let pid = process.processIdentifier
        if pid > 1 && pid != getpgrp() && getpgid(pid) == pid { group = pid }

        let handles = [input.fileHandleForWriting, out.fileHandleForReading, err.fileHandleForReading]
        defer {
            for handle in handles { try? handle.close() }
            if !diagnostics.isEmpty {
                let marker = truncated ? "[truncated] " : ""
                log(.error, "Swiftlet stderr: " + marker + String(decoding: diagnostics, as: UTF8.self))
            }
        }
        var pipes = try handles.enumerated().map { index, handle -> pollfd in
            let fd = handle.fileDescriptor
            let flags = fcntl(fd, F_GETFL)
            guard flags >= 0, fcntl(fd, F_SETFL, flags | O_NONBLOCK) == 0 else { throw Failure.output }
            return pollfd(fd: fd, events: Int16(index == 0 ? POLLOUT : POLLIN), revents: 0)
        }

        var offset = 0
        var chunk = [UInt8](repeating: 0, count: ServerLimits.diagnosticBytes)
        var drainDeadline: NIODeadline?
        while true {
            let now = NIODeadline.now()
            guard now < deadline else { throw Failure.timeout }
            if drainDeadline == nil && !process.isRunning {
                slot = nil
                // Descendants may keep either output open. Never extend this window on progress.
                drainDeadline = now + ServerLimits.outputDrainTimeout
                if pipes[0].fd != -1 {
                    try handles[0].close()
                    pipes[0].fd = -1
                }
            }
            if let drainDeadline {
                if now >= drainDeadline || (pipes[1].fd == -1 && pipes[2].fd == -1) { break }
            }
            let remaining = (min(drainDeadline ?? deadline, deadline) - now).nanoseconds
            // Recheck exit even if a descendant holds a pipe open. Each ready stream
            // gets at most one chunk per turn so continuous stderr cannot starve stdin.
            let wait = pipes.allSatisfy { $0.fd == -1 } ? 1 : 50
            let milliseconds = Int32(min(Int64(wait), max(1, remaining / 1_000_000)))
            if poll(&pipes, 3, milliseconds) < 0 {
                if errno == EINTR { continue }
                throw Failure.output
            }
            for index in pipes.indices where pipes[index].revents != 0 {
                let fd = pipes[index].fd
                if index == 0 {
                    let n = request.withUnsafeBytes { bytes in
                        write(fd, bytes.baseAddress?.advanced(by: offset), bytes.count - offset)
                    }
                    if n < 0 {
                        if errno == EINTR || errno == EAGAIN { continue }
                        guard errno == EPIPE else { throw Failure.input }
                    } else {
                        offset += n
                        if offset < request.count { continue }
                    }
                } else {
                    let n = read(fd, &chunk, chunk.count)
                    if n < 0 {
                        if errno == EINTR || errno == EAGAIN { continue }
                        throw Failure.output
                    }
                    if n > 0 {
                        if index == 1 {
                            guard n <= ServerLimits.stdoutBytes - output.count else { throw Failure.overflow }
                            output.append(contentsOf: chunk.prefix(n))
                        } else {
                            let excess = diagnostics.count + n - ServerLimits.diagnosticBytes
                            if excess > 0 {
                                diagnostics.removeFirst(excess)
                                truncated = true
                            }
                            diagnostics.append(contentsOf: chunk.prefix(n))
                        }
                        continue
                    }
                }
                try handles[index].close()
                pipes[index].fd = -1
            }
        }
        guard process.terminationStatus == 0 else { throw Failure.exit(process.terminationStatus) }
        return output
    }

    private func cleanup() {
        guard launched else { return }
        output = Data()
        signalOwnedGroup(SIGTERM)
        let grace = NIODeadline.now() + ServerLimits.terminationGrace
        while NIODeadline.now() < grace {
            if !process.isRunning {
                slot = nil
                guard let group, kill(-group, 0) == 0 else { return }
            }
            usleep(10_000)
        }
        signalOwnedGroup(SIGKILL)
        process.waitUntilExit()
        slot = nil
    }

    private func signalOwnedGroup(_ signal: Int32) {
        let running = process.isRunning
        if let group {
            // Do not target a replacement leader once the original has been reaped.
            let current = getpgid(group)
            if (current == group && running) || (current == -1 && errno == ESRCH) {
                if kill(-group, signal) == 0 { return }
            }
        }
        if running {
            _ = kill(process.processIdentifier, signal)
        }
    }
}
