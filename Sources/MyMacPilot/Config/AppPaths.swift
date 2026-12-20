import Foundation

struct AppPaths: Sendable {
    let configURL: URL
    let logURL: URL

    init(environment: [String: String]) {
        if let override = environment["MYMACPILOT_STATE_ROOT"], !override.isEmpty {
            let root = URL(fileURLWithPath: override, isDirectory: true)
            configURL = root.appendingPathComponent("Application Support/MyMacPilot/config.json")
            logURL = root.appendingPathComponent("Logs/MyMacPilot/MyMacPilot.log")
            return
        }

        let home = FileManager.default.homeDirectoryForCurrentUser
        configURL = home.appendingPathComponent("Library/Application Support/MyMacPilot/config.json")
        logURL = home.appendingPathComponent("Library/Logs/MyMacPilot/MyMacPilot.log")
    }
}
