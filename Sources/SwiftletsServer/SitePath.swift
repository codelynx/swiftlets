import Foundation

/// A request path decoded once, before any filesystem lookup.
struct SitePath {
    let components: [String]
    let trailingSlash: Bool

    init?(_ uri: String) {
        let path = uri.utf8.prefix { $0 != UInt8(ascii: "?") }
        guard path.first == UInt8(ascii: "/") else { return nil }
        var parts: [String] = []
        for raw in path.split(separator: UInt8(ascii: "/")) {
            guard let part = String(decoding: raw, as: UTF8.self).removingPercentEncoding,
                  part != ".", part != "..",
                  !part.utf8.contains(UInt8(ascii: "/")), !part.utf8.contains(UInt8(ascii: "\\")),
                  !part.utf8.contains(0) else { return nil }
            parts.append(part)
        }
        guard parts.last?.lowercased().hasSuffix(".webbin") != true else { return nil }
        components = parts
        trailingSlash = path.last == UInt8(ascii: "/")
    }

    var route: String {
        "/" + components.joined(separator: "/") + (trailingSlash && !components.isEmpty ? "/" : "")
    }

    var candidates: [String] {
        guard !components.isEmpty else { return ["index"] }
        let relative = components.joined(separator: "/")
        let index = relative + "/index"
        return trailingSlash ? [index] : [relative, index]
    }
}

enum SitePathError: Error {
    case missing
    case rejected(String)
    case lookup(String, Int32)
}

extension ServerConfig {
    func sitePath(_ relative: String, allowMissing: Bool = false) -> String? {
        do {
            return try checkedSitePath(relative, allowMissing: allowMissing)
        } catch SitePathError.missing {
            return nil
        } catch {
            log(.debug, "Rejected path: \(error)")
            return nil
        }
    }

    /// Reject symlinks at every level, including dangling links in a new storage path.
    /// The site root itself is configured by the operator.
    func checkedSitePath(
        _ relative: String, allowMissing: Bool = false, directory: Bool = false
    ) throws -> String {
        var path = siteRoot
        var info = stat()
        for bytes in relative.utf8.split(separator: UInt8(ascii: "/")) {
            let component = String(decoding: bytes, as: UTF8.self)
            guard component != ".", component != ".." else { throw SitePathError.rejected(relative) }
            path += "/" + component
            if lstat(path, &info) != 0 {
                let code = errno
                guard code == ENOENT else { throw SitePathError.lookup(path, code) }
                guard allowMissing else { throw SitePathError.missing }
                continue
            }
            guard (info.st_mode & S_IFMT) != S_IFLNK else { throw SitePathError.rejected(path) }
        }
        if directory && (info.st_mode & S_IFMT) != S_IFDIR {
            throw SitePathError.lookup(path, ENOTDIR)
        }
        return path
    }
}
