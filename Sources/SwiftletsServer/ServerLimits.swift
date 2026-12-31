import ArgumentParser
import Foundation
import NIO

/// Shared by every channel in one server. Never hold the lock across I/O.
final class ServerLimits: @unchecked Sendable {
    static let aggregateBodyBytes = 16 * 1024 * 1024
    static let stdoutBytes = 4 * 1024 * 1024
    static let diagnosticBytes = 16 * 1024
    static let uploadTimeout = TimeAmount.seconds(15)
    static let drainTimeout = TimeAmount.seconds(1)
    static let outputDrainTimeout = TimeAmount.seconds(1)
    static let terminationGrace = TimeAmount.seconds(1)

    let maxChildren: Int
    let maxBodyBytes: Int
    let routeTimeout: TimeAmount

    private let lock = NSLock()
    private var children = 0
    private var bufferedBytes = 0

    init(environment: [String: String] = ProcessInfo.processInfo.environment) throws {
        func positive(_ name: String, default fallback: Int, maximum: Int = Int.max) throws -> Int {
            let key = "SWIFTLETS_" + name
            guard let raw = environment[key] else { return fallback }
            guard let value = Int(raw), value > 0, value <= maximum else {
                throw ValidationError("\(key) must be a positive integer no greater than \(maximum)")
            }
            return value
        }

        maxChildren = try positive("MAX_CHILDREN", default: 32)
        maxBodyBytes = try positive("MAX_BODY_BYTES", default: 1024 * 1024, maximum: Self.aggregateBodyBytes)
        let milliseconds = try positive("ROUTE_TIMEOUT_MS", default: 30_000, maximum: Int.max / 1_000_000)
        routeTimeout = .milliseconds(Int64(milliseconds))
    }

    func reserveBody(_ count: Int) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        guard count <= Self.aggregateBodyBytes - bufferedBytes else { return false }
        bufferedBytes += count
        return true
    }

    func releaseBody(_ count: Int) {
        lock.lock()
        defer { lock.unlock() }
        precondition(bufferedBytes >= count)
        bufferedBytes -= count
    }

    func admit() -> Slot? {
        lock.lock()
        defer { lock.unlock() }
        guard children < maxChildren else { return nil }
        children += 1
        return Slot(owner: self)
    }

    /// The handler owns the slot until handoff. On any early return deinit rolls it back.
    final class Slot: Sendable {
        let deadline: NIODeadline
        private let owner: ServerLimits

        fileprivate init(owner: ServerLimits) {
            self.owner = owner
            deadline = .now() + owner.routeTimeout
        }

        deinit {
            owner.lock.lock()
            owner.children -= 1
            owner.lock.unlock()
        }
    }
}
