import Foundation

public struct Request: Codable, Sendable {
    public let method: String
    public let url: String
    public let headers: [String: String]
    public let body: String?  // Base64 encoded body
    
    /// Route metadata supplied by the server, absent in older request payloads.
    public let context: SwiftletContextData?

    /// Looks up an HTTP field without changing the original header spelling.
    public func header(_ name: String) -> String? {
        headers[name] ?? headers.first { $0.key.caseInsensitiveCompare(name) == .orderedSame }?.value
    }

    func postBody(for mediaType: String) -> Foundation.Data? {
        guard method == "POST",
              let contentType = header("Content-Type"),
              let type = contentType.split(separator: ";", maxSplits: 1, omittingEmptySubsequences: false).first,
              type.trimmingCharacters(in: .whitespaces).caseInsensitiveCompare(mediaType) == .orderedSame,
              let body else { return nil }
        return Foundation.Data(base64Encoded: body)
    }

    // Legacy properties for backward compatibility
    public var path: String { url }
    public var queryParameters: [String: String] {
        guard let components = URLComponents(string: url),
              let queryItems = components.queryItems else { return [:] }
        return queryItems.reduce(into: [:]) { result, item in
            result[item.name] = item.value ?? ""
        }
    }
    
    public init(method: String, url: String, headers: [String: String] = [:], body: String? = nil, context: SwiftletContextData? = nil) {
        self.method = method
        self.url = url
        self.headers = headers
        self.body = body
        self.context = context
    }
    
    // Legacy init for backward compatibility
    public init(method: String, path: String, headers: [String: String] = [:], queryParameters: [String: String] = [:], body: Foundation.Data? = nil, context: SwiftletContextData? = nil) {
        var components = URLComponents()
        components.path = path
        if !queryParameters.isEmpty {
            components.queryItems = queryParameters.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        
        self.init(method: method, url: components.string ?? path, headers: headers,
                  body: body?.base64EncodedString(), context: context)
    }
}

/// Context data passed from server to swiftlet
public struct SwiftletContextData: Codable, Sendable {
    public let routePath: String           // e.g., "/blog/tutorial"
    public let resourcePaths: [String]     // Ordered paths for resource lookup
    public let storagePath: String         // e.g., "var/blog/tutorial/"
    
    public init(routePath: String, resourcePaths: [String], storagePath: String) {
        self.routePath = routePath
        self.resourcePaths = resourcePaths
        self.storagePath = storagePath
    }
}
