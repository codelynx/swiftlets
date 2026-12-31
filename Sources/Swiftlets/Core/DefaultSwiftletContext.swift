import Foundation

/// Default implementation of SwiftletContext
public struct DefaultSwiftletContext: SwiftletContext {
    public let request: Request
    public let resources: Resources
    public let storage: Storage
    public let routePath: String
    
    public init(request: Request) {
        self.request = request
        self.routePath = request.context?.routePath
            ?? URLComponents(string: request.url)?.percentEncodedPath
            ?? request.url
        self.resources = Resources(resourcePaths: request.context?.resourcePaths ?? [])
        self.storage = Storage()
    }
    
    public init(from contextData: SwiftletContextData) {
        self.init(request: Request(method: "GET", url: contextData.routePath, context: contextData))
    }
}
