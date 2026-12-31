import ArgumentParser
import Foundation
import NIO
import NIOHTTP1
import NIOFoundationCompat

// Simple logger for server messages
enum LogLevel {
    case debug, info, warning, error
}

// Platform and architecture detection
func detectPlatform() -> String {
    #if os(macOS)
    return "macos"
    #elseif os(Linux)
    return "linux"
    #else
    return "unknown"
    #endif
}

func detectArchitecture() -> String {
    #if arch(x86_64)
    return "x86_64"
    #elseif arch(arm64)
    return "arm64"
    #else
    return "unknown"
    #endif
}

// Configuration
struct ServerConfig {
    let siteRoot: String
    let host: String
    let port: Int
    let debug: Bool
    let limits: ServerLimits
    
    // Computed properties
    var webRoot: String {
        "\(siteRoot)/web"
    }
    
    static func resolve(siteRoot: String, cliHost: String?, cliPort: Int?, debug: Bool) throws -> ServerConfig {
        // Host: CLI argument > environment variable > default
        let host = cliHost 
            ?? ProcessInfo.processInfo.environment["SWIFTLETS_HOST"] 
            ?? "127.0.0.1"
            
        // Port: CLI argument > environment variable > default
        let port = cliPort 
            ?? Int(ProcessInfo.processInfo.environment["SWIFTLETS_PORT"] ?? "") 
            ?? 8080
        
        return ServerConfig(
            // Route processes change working directory before reading shared resources.
            siteRoot: URL(fileURLWithPath: siteRoot, isDirectory: true).standardizedFileURL.path,
            host: host,
            port: port,
            debug: debug,
            limits: try ServerLimits()
        )
    }
}

// Global debug flag - using nonisolated(unsafe) since it's only set once at startup
nonisolated(unsafe) var globalDebugEnabled = false

func log(_ level: LogLevel, _ message: String) {
    let timestamp = ISO8601DateFormatter().string(from: Date())
    let prefix: String
    
    switch level {
    case .debug:
        if !globalDebugEnabled {
            return
        }
        prefix = "[DEBUG]"
    case .info:
        prefix = "[INFO]"
    case .warning:
        prefix = "[WARN]"
    case .error:
        prefix = "[ERROR]"
    }
    
    let line = "\(timestamp) \(prefix) \(message)\n"
    try? FileHandle.standardOutput.write(contentsOf: Data(line.utf8))
}

// Simple HTTP handler that executes swiftlets
// Marked as @unchecked Sendable because NIO ensures this handler is only used on a single event loop
final class SwiftletHTTPHandler: ChannelInboundHandler, @unchecked Sendable {
    typealias InboundIn = HTTPServerRequestPart
    typealias OutboundOut = HTTPServerResponsePart
    
    private let config: ServerConfig
    private var accumulatedData = Data()
    private var requestHead: HTTPRequestHead?
    private var bodyTimer: Scheduled<Void>?
    private var draining = false

    init(config: ServerConfig) {
        self.config = config
    }

    private func takeBody() -> Data {
        bodyTimer?.cancel()
        bodyTimer = nil
        requestHead = nil
        defer { accumulatedData = Data() }
        return accumulatedData
    }

    func channelInactive(context: ChannelHandlerContext) {
        config.limits.releaseBody(takeBody().count)
        context.fireChannelInactive()
    }

    private func rejectUpload(_ context: ChannelHandlerContext, _ status: HTTPResponseStatus) {
        draining = true
        config.limits.releaseBody(takeBody().count)
        sendErrorResponse(context: context, status: status, message: status.reasonPhrase)
        // Keep reading and discarding bytes briefly to avoid a reset hiding the response.
        let channel = context.channel
        context.eventLoop.scheduleTask(in: ServerLimits.drainTimeout) {
            channel.close(promise: nil)
        }
    }

    func channelRead(context: ChannelHandlerContext, data: NIOAny) {
        guard !draining else { return }
        switch unwrapInboundIn(data) {
        case .head(let head):
            requestHead = head
            if let length = head.headers.first(name: "Content-Length").flatMap(UInt64.init),
               length > UInt64(config.limits.maxBodyBytes) {
                rejectUpload(context, .payloadTooLarge)
                return
            }
            let bound = NIOLoopBound(context, eventLoop: context.eventLoop)
            bodyTimer = context.eventLoop.scheduleTask(in: ServerLimits.uploadTimeout) {
                self.rejectUpload(bound.value, .requestTimeout)
            }
        case .body(let buffer):
            let count = buffer.readableBytes
            guard count <= config.limits.maxBodyBytes - accumulatedData.count else {
                rejectUpload(context, .payloadTooLarge)
                return
            }
            guard config.limits.reserveBody(count) else {
                rejectUpload(context, .serviceUnavailable)
                return
            }
            accumulatedData.append(contentsOf: buffer.readableBytesView)
        case .end:
            guard let head = requestHead else { return }
            // A synchronous response can deliver a pipelined request reentrantly.
            let body = takeBody()
            defer { config.limits.releaseBody(body.count) }

            guard let path = SitePath(head.uri) else {
                let rawPath = head.uri.prefix { $0 != "?" }
                log(.debug, "Rejected request path: \(String(reflecting: String(rawPath)))")
                sendErrorResponse(context: context, status: .notFound, message: "Not Found")
                return
            }
            handleWebbinRequest(path: path, request: head, body: body, context: context)
        }
    }

    private func handleWebbinRequest(
        path: SitePath, request: HTTPRequestHead, body: Data, context: ChannelHandlerContext
    ) {
        let files = FileManager.default
        let candidates = path.candidates
        var isDirectory: ObjCBool = false
        if let relative = candidates.first, (!path.trailingSlash || path.components.isEmpty),
           let file = config.sitePath("web/" + relative),
           files.fileExists(atPath: file, isDirectory: &isDirectory), !isDirectory.boolValue {
            serveStaticFile(path: file, context: context)
            return
        }

        // The marker and executable share the same validated relative path.
        for candidate in candidates {
            guard let marker = config.sitePath("web/" + candidate + ".webbin"),
                  files.fileExists(atPath: marker, isDirectory: &isDirectory), !isDirectory.boolValue,
                  let executable = config.sitePath("bin/" + candidate) else { continue }
            executeSwiftlet(executablePath: executable, path: path, request: request, body: body, context: context)
            return
        }
        log(.warning, "No route found: \(String(reflecting: path.route))")
        sendErrorResponse(context: context, status: .notFound, message: "Not Found")
    }

    private func serveStaticFile(path: String, context: ChannelHandlerContext) {
        guard let data = FileManager.default.contents(atPath: path) else {
            sendErrorResponse(context: context, status: .notFound, message: "File not found")
            return
        }
        
        // Detect MIME type based on file extension
        let mimeType = getMimeType(for: path)
        
        var headers = HTTPHeaders()
        headers.add(name: "Content-Type", value: mimeType)
        headers.add(name: "Content-Length", value: String(data.count))
        
        let head = HTTPResponseHead(version: .http1_1, status: .ok, headers: headers)
        context.write(wrapOutboundOut(.head(head)), promise: nil)
        
        let buffer = context.channel.allocator.buffer(bytes: data)
        context.write(wrapOutboundOut(.body(.byteBuffer(buffer))), promise: nil)
        context.writeAndFlush(wrapOutboundOut(.end(nil)), promise: nil)
        
        log(.info, "Served static file: \(path) (\(data.count) bytes)")
    }
    
    private func getMimeType(for path: String) -> String {
        let ext = URL(fileURLWithPath: path).pathExtension.lowercased()
        switch ext {
        case "html", "htm": return "text/html; charset=utf-8"
        case "css": return "text/css; charset=utf-8"
        case "js": return "application/javascript; charset=utf-8"
        case "json": return "application/json; charset=utf-8"
        case "png": return "image/png"
        case "jpg", "jpeg": return "image/jpeg"
        case "gif": return "image/gif"
        case "svg": return "image/svg+xml"
        case "pdf": return "application/pdf"
        case "txt": return "text/plain; charset=utf-8"
        case "xml": return "application/xml; charset=utf-8"
        default: return "application/octet-stream"
        }
    }
    
    private func executeSwiftlet(executablePath: String, path: SitePath, request: HTTPRequestHead, body: Data, context: ChannelHandlerContext) {
        // Check if executable exists
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: executablePath) && fileManager.isExecutableFile(atPath: executablePath) else {
            log(.error, "Executable not found or not executable: \(executablePath)")
            sendErrorResponse(context: context, status: .internalServerError, message: "Executable not found")
            return
        }
        
        log(.debug, "Executing swiftlet: \(executablePath)")
        
        guard let slot = config.limits.admit() else {
            sendErrorResponse(context: context, status: .serviceUnavailable, message: "Server busy")
            return
        }
        let resources: [String]
        do {
            resources = try resourcePaths(for: path)
        } catch {
            log(.error, "Resource directory unavailable: \(error)")
            sendErrorResponse(context: context, status: .internalServerError, message: "Resources unavailable")
            return
        }

        guard let varPath = config.sitePath("var" + path.route, allowMissing: true) else {
            sendErrorResponse(context: context, status: .notFound, message: "Not Found")
            return
        }
        do {
            try fileManager.createDirectory(atPath: varPath, withIntermediateDirectories: true)
        } catch {
            sendErrorResponse(context: context, status: .internalServerError, message: "Storage unavailable")
            return
        }

        // Prepare environment variables
        var environment = ProcessInfo.processInfo.environment
        environment["REQUEST_METHOD"] = request.method.rawValue
        environment["REQUEST_PATH"] = request.uri
        environment["REQUEST_VERSION"] = String(describing: request.version)
        
        // Convert headers to JSON
        var headers: [String: String] = [:]
        for (name, value) in request.headers {
            headers[name.lowercased()] = value
        }
        if let headersData = try? JSONSerialization.data(withJSONObject: headers),
           let headersJSON = String(data: headersData, encoding: .utf8) {
            environment["REQUEST_HEADERS"] = headersJSON
        }
        
        // Create process
        let process = Process()
        process.executableURL = URL(fileURLWithPath: executablePath)
        process.environment = environment
        process.currentDirectoryURL = URL(fileURLWithPath: varPath)
        
        // Create Request JSON with context
        var requestDict: [String: Any] = [
            "method": request.method.rawValue,
            "url": request.uri,
            "headers": headers,
            "context": [
                "routePath": path.route,
                "resourcePaths": resources,
                "storagePath": "."
            ]
        ]
        
        if !body.isEmpty {
            requestDict["body"] = body.base64EncodedString()
        } else {
            requestDict["body"] = NSNull()
        }
        
        do {
            let data = try JSONSerialization.data(withJSONObject: requestDict)
            let boundContext = NIOLoopBound(context, eventLoop: context.eventLoop)
            RouteProcess.run(process, request: data, slot: slot, on: context.eventLoop).whenComplete { result in
                let context = boundContext.value
                guard context.channel.isActive else { return }
                switch result {
                case .success(let bytes):
                    if let output = String(data: bytes, encoding: .utf8) {
                        self.parseAndSendResponse(output: output, context: context)
                    } else {
                        self.sendErrorResponse(context: context, status: .internalServerError, message: "Invalid swiftlet output")
                    }
                case .failure(let error):
                    if let failure = error as? RouteProcess.Failure {
                        switch failure {
                        case .timeout:
                            self.sendErrorResponse(context: context, status: .gatewayTimeout, message: "Route timed out")
                            return
                        case .overflow:
                            self.sendErrorResponse(context: context, status: .badGateway, message: "Route output too large")
                            return
                        default:
                            break
                        }
                    }
                    log(.error, "Swiftlet failed: \(error)")
                    self.sendErrorResponse(context: context, status: .internalServerError, message: "Swiftlet failed")
                }
            }
        } catch {
            log(.error, "Failed to execute swiftlet: \(error)")
            sendErrorResponse(context: context, status: .internalServerError, message: "Failed to execute swiftlet")
        }
    }

    private func parseAndSendResponse(output: String, context: ChannelHandlerContext) {
        var status = HTTPResponseStatus.ok
        var headers = HTTPHeaders()
        var body = ""
        
        // First, try to decode as Base64-encoded JSON (new format)
        let trimmedOutput = output.trimmingCharacters(in: .whitespacesAndNewlines)
        if let base64Data = Data(base64Encoded: trimmedOutput),
           let json = try? JSONSerialization.jsonObject(with: base64Data) as? [String: Any],
           let statusCode = json["status"] as? Int,
           let responseHeaders = json["headers"] as? [String: String],
           let responseBody = json["body"] as? String {
            
            status = HTTPResponseStatus(statusCode: statusCode)
            for (name, value) in responseHeaders {
                headers.add(name: name, value: value)
            }
            body = responseBody
            
        }
        // Try to parse as plain JSON (old format)
        else if let data = output.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let statusCode = json["status"] as? Int,
           let responseHeaders = json["headers"] as? [String: String],
           let responseBody = json["body"] as? String {
            
            status = HTTPResponseStatus(statusCode: statusCode)
            for (name, value) in responseHeaders {
                headers.add(name: name, value: value)
            }
            body = responseBody
            
        } else {
            // Fall back to plain text parsing
            let parts = output.components(separatedBy: "\n\n")
            
            if parts.count >= 2 {
                // Parse headers
                let headerLines = parts[0].components(separatedBy: "\n")
                for line in headerLines {
                    if line.hasPrefix("Status:") {
                        let statusCode = line.replacingOccurrences(of: "Status:", with: "").trimmingCharacters(in: .whitespaces)
                        if let code = Int(statusCode) {
                            status = HTTPResponseStatus(statusCode: code)
                        }
                    } else if let colonIndex = line.firstIndex(of: ":") {
                        let name = String(line[..<colonIndex]).trimmingCharacters(in: .whitespaces)
                        let value = String(line[line.index(after: colonIndex)...]).trimmingCharacters(in: .whitespaces)
                        headers.add(name: name, value: value)
                    }
                }
                
                // Rest is body
                body = parts[1...].joined(separator: "\n\n")
            } else {
                // No headers, entire output is body
                body = output
                headers.add(name: "Content-Type", value: "text/html; charset=utf-8")
            }
        }
        
        // Send response
        let head = HTTPResponseHead(version: .http1_1, status: status, headers: headers)
        context.write(wrapOutboundOut(.head(head)), promise: nil)
        
        if !body.isEmpty {
            let buffer = context.channel.allocator.buffer(string: body)
            context.write(wrapOutboundOut(.body(.byteBuffer(buffer))), promise: nil)
        }
        
        context.writeAndFlush(wrapOutboundOut(.end(nil)), promise: nil)
    }
    
    private func sendErrorResponse(context: ChannelHandlerContext, status: HTTPResponseStatus, message: String) {
        var headers = HTTPHeaders()
        headers.add(name: "Content-Type", value: "text/plain; charset=utf-8")
        headers.add(name: "Content-Length", value: String(message.utf8.count))
        if status == .serviceUnavailable { headers.add(name: "Retry-After", value: "1") }
        if draining { headers.add(name: "Connection", value: "close") }
        
        let head = HTTPResponseHead(version: .http1_1, status: status, headers: headers)
        context.write(wrapOutboundOut(.head(head)), promise: nil)
        
        let buffer = context.channel.allocator.buffer(string: message)
        context.write(wrapOutboundOut(.body(.byteBuffer(buffer))), promise: nil)
        
        context.writeAndFlush(wrapOutboundOut(.end(nil)), promise: nil)
    }
    
    private func resourcePaths(for path: SitePath) throws -> [String] {
        var paths: [String] = []
        for count in (0...path.components.count).reversed() {
            let relative = (["src"] + path.components.prefix(count) + [".res"]).joined(separator: "/")
            do {
                let directory = try config.checkedSitePath(relative, directory: true)
                paths.append(directory + "/")
            } catch SitePathError.missing {
                continue
            }
        }
        return paths
    }
}

// Main command
struct SwiftletsServer: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "swiftlets-server",
        abstract: "Swiftlets web server with file-based routing",
        version: "1.0.0"
    )
    
    @Argument(help: "Site root directory containing web/ and bin/ subdirectories")
    var siteRoot: String?
    
    @Option(name: [.short, .customLong("port")], help: "Port to listen on")
    var port: Int?
    
    @Option(name: [.short, .customLong("host")], help: "Host address to bind to")
    var host: String?
    
    @Flag(name: .long, help: "Enable debug logging")
    var debug: Bool = false
    
    func run() throws {
        // A route may exit before reading all of stdin. Report EPIPE to the writer.
        signal(SIGPIPE, SIG_IGN)

        // Enable debug logging if requested
        globalDebugEnabled = debug
        
        // Determine site root
        let sitePath = siteRoot ?? FileManager.default.currentDirectoryPath
        
        // Create configuration
        let config = try ServerConfig.resolve(
            siteRoot: sitePath,
            cliHost: host,
            cliPort: port,
            debug: debug
        )
        
        // Log configuration
        log(.info, "Server Configuration:")
        log(.info, "  Site Root: \(config.siteRoot)")
        log(.info, "  Web Root: \(config.webRoot)")
        log(.info, "  Host: \(config.host)")
        log(.info, "  Port: \(config.port)")
        log(.info, "  Platform: \(detectPlatform())/\(detectArchitecture())")
        
        log(.info, "Route limits: \(config.limits.maxChildren) children, \(config.limits.maxBodyBytes) body bytes, \(config.limits.routeTimeout.nanoseconds / 1_000_000) ms")

        // Check if web root exists
        let fileManager = FileManager.default
        var isDirectory: ObjCBool = false
        if !fileManager.fileExists(atPath: config.webRoot, isDirectory: &isDirectory) || !isDirectory.boolValue {
            log(.warning, "Web root directory not found: \(config.webRoot)")
            log(.info, "Creating web root directory...")
            try? fileManager.createDirectory(atPath: config.webRoot, withIntermediateDirectories: true)
        }
        
        
        // Start server
        let group = MultiThreadedEventLoopGroup(numberOfThreads: System.coreCount)
        defer {
            try! group.syncShutdownGracefully()
        }
        
        let bootstrap = ServerBootstrap(group: group)
            .serverChannelOption(ChannelOptions.backlog, value: 256)
            .serverChannelOption(ChannelOptions.socketOption(.so_reuseaddr), value: 1)
            .childChannelInitializer { channel in
                channel.pipeline.configureHTTPServerPipeline().flatMap {
                    channel.pipeline.addHandler(SwiftletHTTPHandler(config: config))
                }
            }
            .childChannelOption(ChannelOptions.socketOption(.so_reuseaddr), value: 1)
            .childChannelOption(ChannelOptions.maxMessagesPerRead, value: 16)
            .childChannelOption(ChannelOptions.recvAllocator, value: AdaptiveRecvByteBufferAllocator())
        
        log(.info, "Starting Swiftlets server on \(config.host):\(config.port)")
        log(.info, "Visit http://\(config.host):\(config.port)/ to test")
        
        let channel = try bootstrap.bind(host: config.host, port: config.port).wait()
        
        // Wait for server to close
        try channel.closeFuture.wait()
    }
}

SwiftletsServer.main()
