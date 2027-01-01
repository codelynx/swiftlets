import ArgumentParser
import Foundation

enum Starter {
    static func create(at site: URL, force: Bool) throws {
        let files = FileManager.default
        let template = Installation.resources.appendingPathComponent("templates/blank")
        let directories = ["src", "web"].map { site.appendingPathComponent($0) }

        // Validate the entire plan before modifying an existing site, including dangling links.
        for directory in directories {
            if (try? files.destinationOfSymbolicLink(atPath: directory.path)) != nil {
                throw ValidationError("Refusing symbolic link at \(directory.path).")
            }
            var isDirectory: ObjCBool = false
            if files.fileExists(atPath: directory.path, isDirectory: &isDirectory), !isDirectory.boolValue {
                throw ValidationError("Expected a directory at \(directory.path).")
            }
        }
        let starter = try ["src/index.swift", ".gitignore", "README.md"].map { name -> (URL, Data) in
            let target = site.appendingPathComponent(name)
            if (try? files.destinationOfSymbolicLink(atPath: target.path)) != nil {
                throw ValidationError("Refusing symbolic link at \(target.path).")
            }
            if files.fileExists(atPath: target.path) {
                guard force else { throw ValidationError("\(name) already exists. Use --force to replace starter files.") }
                guard try target.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true else {
                    throw ValidationError("Expected a file at \(target.path).")
                }
            }
            return (target, try Data(contentsOf: template.appendingPathComponent(name)))
        }
        for directory in directories {
            try files.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        for (target, data) in starter {
            try data.write(to: target, options: force ? .atomic : .withoutOverwriting)
        }
    }
}
