import Foundation
import NIO

/// Service all three pipes independently so neither side must fit its message in a pipe buffer.
enum RouteProcess {
    enum Failure: Error {
        case input
        case output
        case exit(Int32)
    }

    static func run(_ process: Process, request: Data, on loop: EventLoop) throws -> EventLoopFuture<Data> {
        let input = Pipe()
        let output = Pipe()
        let errors = Pipe()
        process.standardInput = input
        process.standardOutput = output
        process.standardError = errors

        let exit = loop.makePromise(of: Int32.self)
        process.terminationHandler = { child in
            // Check the status only after both streams have drained.
            exit.succeed(child.terminationStatus)
        }
        do {
            try process.run()
        } catch {
            exit.fail(error)
            throw error
        }

        let stdout = read(output.fileHandleForReading, on: loop)
        // Drain and log diagnostics independently of the child's exit status.
        let stderr = read(errors.fileHandleForReading, on: loop).map { diagnostics in
            if !diagnostics.isEmpty {
                log(.error, "Swiftlet stderr: " + String(decoding: diagnostics, as: UTF8.self))
            }
        }
        let written = loop.makePromise(of: Void.self)
        let writer = input.fileHandleForWriting
        // On Linux DispatchIO can leave a full pipe pending after the reader exits.
        // Write off the event loop so the kernel reports EPIPE directly.
        DispatchQueue.global().async {
            defer { try? writer.close() }
            written.completeWith(Result { try sendRequest(request, to: writer.fileDescriptor) })
        }

        let drained = stdout.and(stderr).and(written.futureResult).map { streams, _ in streams.0 }
        return drained.and(exit.futureResult).flatMapThrowing { data, status in
            guard status == 0 else { throw Failure.exit(status) }
            return data
        }
    }

    private static func sendRequest(_ request: Data, to descriptor: Int32) throws {
        try request.withUnsafeBytes { bytes in
            guard let start = bytes.baseAddress else { return }
            var offset = 0
            while offset < bytes.count {
                let count = write(descriptor, start.advanced(by: offset), bytes.count - offset)
                if count > 0 {
                    offset += count
                } else if count < 0 && errno == EINTR {
                    continue
                } else if count < 0 && errno == EPIPE {
                    // The route may ignore stdin. Its exit status still determines success.
                    return
                } else {
                    throw Failure.input
                }
            }
        }
    }

    private static func read(_ handle: FileHandle, on loop: EventLoop) -> EventLoopFuture<Data> {
        let promise = loop.makePromise(of: Data.self)
        let queue = DispatchQueue(label: "swiftlets.route.read")
        let stream = DispatchIO(type: .stream, fileDescriptor: handle.fileDescriptor, queue: queue) { _ in
            try? handle.close()
        }
        var buffer = Data()
        stream.read(offset: 0, length: Int.max, queue: queue) { done, chunk, error in
            if let chunk { buffer.append(contentsOf: chunk) }
            guard done else { return }
            stream.close()
            if error == 0 {
                promise.succeed(buffer)
            } else {
                promise.fail(Failure.output)
            }
        }
        return promise.futureResult
    }
}
