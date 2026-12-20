import Foundation

actor FileLogger {
    enum Level: String, Sendable {
        case info = "INFO"
        case warning = "WARNING"
        case error = "ERROR"
    }

    private let logURL: URL
    private let formatter: ISO8601DateFormatter

    init(logURL: URL) throws {
        self.logURL = logURL
        self.formatter = ISO8601DateFormatter()

        try FileManager.default.createDirectory(
            at: logURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        if !FileManager.default.fileExists(atPath: logURL.path) {
            try Data().write(to: logURL, options: .atomic)
        }
    }

    func info(_ message: String) {
        write(.info, message)
    }

    func warning(_ message: String) {
        write(.warning, message)
    }

    func error(_ message: String) {
        write(.error, message)
    }

    private func write(_ level: Level, _ message: String) {
        let line = "\(formatter.string(from: Date())) [\(level.rawValue)] \(message)\n"

        do {
            let handle = try FileHandle(forWritingTo: logURL)
            try handle.seekToEnd()
            try handle.write(contentsOf: Data(line.utf8))
            try handle.close()
        } catch {
            let fallback = "MyMacPilot logger error: \(error); original message: \(line)"
            FileHandle.standardError.write(Data(fallback.utf8))
        }
    }
}
