import Foundation

/// Default implementation of SwiftletContext
public struct DefaultSwiftletContext: SwiftletContext {
    public let request: Request
    public let resources: Resources
    public let storage: Storage
    /// Decoded route path without the query string. The original URI remains in request.url.
    public let routePath: String
    
    public init(request: Request) {
        self.request = request
        self.routePath = request.context?.routePath
            ?? URLComponents(string: request.url)?.path
            ?? String(request.url.prefix { $0 != "?" })
        self.resources = Resources(resourcePaths: request.context?.resourcePaths ?? [])
        self.storage = Storage()
    }
    
    public init(from contextData: SwiftletContextData) {
        self.init(request: Request(method: "GET", url: contextData.routePath, context: contextData))
    }
}
