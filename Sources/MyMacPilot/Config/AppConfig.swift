import Foundation

struct AppConfig: Codable, Equatable, Sendable {
    var vmName: String
    var windowsThemeScriptPath: String
    var enabled: Bool

    private enum CodingKeys: String, CodingKey {
        case vmName
        case windowsThemeScriptPath
        case enabled
        case themeSync
    }

    private struct LegacyThemeSync: Decodable {
        var vmName: String?
        var scriptPath: String?
        var enabled: Bool?
    }

    static let `default` = AppConfig(
        vmName: "Windows 11",
        windowsThemeScriptPath: #"C:\home\Script\ThemeSync\Set-Theme.ps1"#,
        enabled: true
    )

    init(vmName: String, windowsThemeScriptPath: String, enabled: Bool) {
        self.vmName = vmName
        self.windowsThemeScriptPath = windowsThemeScriptPath
        self.enabled = enabled
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let legacy = try? container.decodeIfPresent(LegacyThemeSync.self, forKey: .themeSync)

        let decodedVMName = try? container.decodeIfPresent(String.self, forKey: .vmName)
        let decodedScriptPath = try? container.decodeIfPresent(
            String.self,
            forKey: .windowsThemeScriptPath
        )
        let decodedEnabled = try? container.decodeIfPresent(Bool.self, forKey: .enabled)

        self.vmName = Self.nonEmpty(decodedVMName ?? legacy?.vmName) ?? Self.default.vmName
        self.windowsThemeScriptPath = Self.nonEmpty(decodedScriptPath ?? legacy?.scriptPath)
            ?? Self.default.windowsThemeScriptPath
        self.enabled = decodedEnabled ?? legacy?.enabled ?? Self.default.enabled
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(vmName, forKey: .vmName)
        try container.encode(windowsThemeScriptPath, forKey: .windowsThemeScriptPath)
        try container.encode(enabled, forKey: .enabled)
    }

    private static func nonEmpty(_ value: String?) -> String? {
        guard let value else { return nil }
        return value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : value
    }
}

struct ConfigStore: Sendable {
    let configURL: URL

    func loadOrCreate() throws -> AppConfig {
        let fileManager = FileManager.default
        try fileManager.createDirectory(
            at: configURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )

        if !fileManager.fileExists(atPath: configURL.path) {
            let data = try Self.encoder.encode(AppConfig.default)
            try data.write(to: configURL, options: .atomic)
            return .default
        }

        let data = try Data(contentsOf: configURL)
        let config = try JSONDecoder().decode(AppConfig.self, from: data)
        let normalizedData = try Self.encoder.encode(config)

        if normalizedData != data {
            let backupURL = configURL.appendingPathExtension("backup")
            if !fileManager.fileExists(atPath: backupURL.path) {
                try data.write(to: backupURL, options: .atomic)
            }
            try normalizedData.write(to: configURL, options: .atomic)
        }

        return config
    }

    private static var encoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return encoder
    }
}
