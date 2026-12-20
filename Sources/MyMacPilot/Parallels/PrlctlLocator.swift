import Foundation

enum PrlctlLocator {
    static func locate(environment: [String: String], fileManager: FileManager = .default) -> URL? {
        var candidates: [String] = []

        if let path = environment["PATH"] {
            candidates.append(contentsOf: path.split(separator: ":").map {
                URL(fileURLWithPath: String($0), isDirectory: true)
                    .appendingPathComponent("prlctl")
                    .path
            })
        }

        candidates.append(contentsOf: [
            "/usr/local/bin/prlctl",
            "/opt/homebrew/bin/prlctl",
            "/Applications/Parallels Desktop.app/Contents/MacOS/prlctl"
        ])

        var seen = Set<String>()
        for candidate in candidates where seen.insert(candidate).inserted {
            if fileManager.isExecutableFile(atPath: candidate) {
                return URL(fileURLWithPath: candidate)
            }
        }
        return nil
    }
}
