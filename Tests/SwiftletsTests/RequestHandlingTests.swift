import Foundation
import XCTest
@testable import Swiftlets

final class RequestHandlingTests: XCTestCase {
    private func withRequest(_ request: Request, check: () throws -> Void) rethrows {
        try SwiftletContextKey.$current.withValue(DefaultSwiftletContext(request: request), operation: check)
    }

    func testFormPreservesEmptyValuesAndDecodesNamesAndValuesOnce() {
        let request = Request(
            method: "POST", path: "/contact",
            headers: ["content-type": "application/x-www-form-urlencoded; charset=UTF-8"],
            body: Data("full+name=Ben+Lee&message=C%2B%2B+%26+caf%C3%A9%3D&empty=&x=1&x=2".utf8)
        )
        withRequest(request) {
            XCTAssertEqual(FormValue("full name").wrappedValue, "Ben Lee")
            XCTAssertEqual(FormValue("message").wrappedValue, "C++ & café=")
            XCTAssertEqual(FormValue("empty", default: "fallback").wrappedValue, "")
            XCTAssertEqual(FormValue("missing", default: "fallback").wrappedValue, "fallback")
            XCTAssertEqual(FormValue("x").wrappedValue, "2")
        }
    }

    func testJSONAcceptsServerAndDirectHeaderSpellings() {
        for key in ["content-type", "Content-Type", "CONTENT-TYPE"] {
            let request = Request(
                method: "POST", path: "/api",
                headers: [key: "Application/JSON; charset=utf-8"],
                body: Data(#"{"name":"Ben"}"#.utf8)
            )
            withRequest(request) {
                XCTAssertEqual(JSONBody<[String: String]>().wrappedValue?["name"], "Ben")
            }
        }
    }

    func testEmptyJSONPostUsesDefaultButMalformedJSONReturnsNil() throws {
        let wire = #"{"method":"POST","url":"/api","headers":{"content-type":"application/json"},"body":null}"#
        let empty = try JSONDecoder().decode(Request.self, from: Data(wire.utf8))
        withRequest(empty) {
            XCTAssertEqual(JSONBody<Int>(default: 7).wrappedValue, 7)
        }

        let malformed = Request(
            method: "POST", path: "/api", headers: ["content-type": "application/json"],
            body: Data("invalid".utf8)
        )
        withRequest(malformed) {
            XCTAssertNil(JSONBody<Int>(default: 7).wrappedValue)
        }
    }

    func testBodyWrappersRequirePOSTAndMatchingMediaType() {
        for (method, type) in [("GET", "application/json"), ("POST", "application/jsonp")] {
            let request = Request(
                method: method, path: "/", headers: ["Content-Type": type], body: Data("42".utf8)
            )
            withRequest(request) {
                XCTAssertEqual(JSONBody<Int>(default: 7).wrappedValue, 7)
                XCTAssertNil(FormValue("name").wrappedValue)
            }
        }
    }

    func testCookieHeaderIsCaseInsensitiveAndCookieNameIsExact() {
        for key in ["cookie", "Cookie", "CoOkIe"] {
            let request = Request(method: "GET", url: "/", headers: [key: "id=a==; theme=dark; empty="])
            withRequest(request) {
                XCTAssertEqual(Cookie("theme", default: "light").wrappedValue, "dark")
                XCTAssertEqual(Cookie("id").wrappedValue, "a==")
                XCTAssertEqual(Cookie("empty", default: "fallback").wrappedValue, "")
                XCTAssertNil(Cookie("Theme").wrappedValue)
            }
        }
    }

    func testLegacyRequestWithoutContextSeparatesQueryFromRoute() throws {
        let wire = #"{"method":"GET","url":"/project?id=weatherapp","headers":{}}"#
        let request = try JSONDecoder().decode(Request.self, from: Data(wire.utf8))
        withRequest(request) {
            XCTAssertEqual(Environment(.routePath).wrappedValue as? String, "/project")
            XCTAssertEqual(Query("id").wrappedValue, "weatherapp")
            XCTAssertEqual(request.url, "/project?id=weatherapp")
        }
    }

    func testRoutePathDecodesOnlyWhenContextIsAbsent() {
        let url = "/a%20b/%2520?name=Ben"
        let request = Request(method: "GET", url: url)
        XCTAssertEqual(DefaultSwiftletContext(request: request).routePath, "/a b/%20")
        let metadata = SwiftletContextData(routePath: "/a b/%20", resourcePaths: [], storagePath: ".")
        let routed = Request(method: "GET", url: url, context: metadata)
        XCTAssertEqual(DefaultSwiftletContext(request: routed).routePath, "/a b/%20")
    }

    func testServerContextSurvivesDecodingAndResolvesNearestResource() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let child = root.appendingPathComponent("child")
        try FileManager.default.createDirectory(at: child, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try Data("root".utf8).write(to: root.appendingPathComponent("title"))
        try Data("child".utf8).write(to: child.appendingPathComponent("title"))
        try Data("shared".utf8).write(to: root.appendingPathComponent("footer"))

        let wire: [String: Any] = [
            "method": "GET", "url": "/page?lang=en", "headers": [:], "body": NSNull(),
            "context": [
                "routePath": "/resolved", "storagePath": ".",
                "resourcePaths": [child.path, root.path + "/"]
            ]
        ]
        let data = try JSONSerialization.data(withJSONObject: wire)
        let request = try JSONDecoder().decode(Request.self, from: data)
        try withRequest(request) {
            let resources = try XCTUnwrap(Environment(.resources).wrappedValue as? Resources)
            XCTAssertEqual(Environment(.routePath).wrappedValue as? String, "/resolved")
            XCTAssertEqual(Query("lang").wrappedValue, "en")
            XCTAssertEqual(try resources.read(named: "title"), Data("child".utf8))
            XCTAssertEqual(try resources.read(named: "footer"), Data("shared".utf8))
            XCTAssertThrowsError(try resources.read(named: "unknown"))
        }
    }

    func testResourcesStayInsideTheLookupDirectory() throws {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let directory = root.appendingPathComponent("resources")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let outside = root.appendingPathComponent("outside")
        try Data("outside".utf8).write(to: outside)
        try FileManager.default.createSymbolicLink(
            at: directory.appendingPathComponent("link"), withDestinationURL: outside
        )

        // A rejected override must not silently fall back to an inherited file.
        try Data("inherited".utf8).write(to: root.appendingPathComponent("link"))
        let resources = Resources(resourcePaths: [directory.path + "/", root.path])
        XCTAssertThrowsError(try resources.read(named: "../outside"))
        XCTAssertThrowsError(try resources.read(named: "link"))
    }

    func testLegacyInitializerPreservesContextThroughRoundTrip() throws {
        let context = SwiftletContextData(routePath: "/resolved", resourcePaths: [], storagePath: ".")
        let request = Request(method: "GET", path: "/alias", context: context)
        let decoded = try JSONDecoder().decode(Request.self, from: JSONEncoder().encode(request))
        XCTAssertEqual(DefaultSwiftletContext(request: decoded).routePath, "/resolved")
    }
}
