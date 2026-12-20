import Foundation

actor ParallelsService {
    private let config: AppConfig
    private let runner: ProcessRunner
    private let logger: FileLogger
    private let prlctlURL: URL?

    init(
        config: AppConfig,
        runner: ProcessRunner,
        logger: FileLogger,
        environment: [String: String]
    ) {
        self.config = config
        self.runner = runner
        self.logger = logger
        self.prlctlURL = PrlctlLocator.locate(environment: environment)
    }

    func sync(theme: MacTheme) async {
        guard let prlctlURL else {
            await logger.error(
                "prlctl execution failed: executable not found in PATH or known Parallels locations"
            )
            return
        }

        do {
            let status = try await runner.run(
                executableURL: prlctlURL,
                arguments: ["status", config.vmName]
            )

            let statusText = "\(status.standardOutput)\n\(status.standardError)".lowercased()
            guard status.exitCode == 0, statusText.contains("running") else {
                await logger.warning(
                    "Windows VM not running; skipped \(theme.rawValue) sync "
                        + "(vm=\(config.vmName), exit=\(status.exitCode), output=\(summarize(statusText)))"
                )
                return
            }

            let result = try await runner.run(
                executableURL: prlctlURL,
                arguments: [
                    "exec",
                    config.vmName,
                    "powershell.exe",
                    "-NoProfile",
                    "-ExecutionPolicy",
                    "Bypass",
                    "-File",
                    config.windowsThemeScriptPath,
                    theme.rawValue
                ]
            )

            guard result.exitCode == 0 else {
                let details = summarize("\(result.standardOutput) \(result.standardError)")
                await logger.error(
                    "PowerShell returned error while syncing \(theme.rawValue) "
                        + "(prlctl exit=\(result.exitCode), output=\(details))"
                )
                return
            }

            await logger.info(
                "Windows theme sync succeeded: \(theme.displayName) (vm=\(config.vmName))"
            )
        } catch {
            await logger.error("prlctl execution failed: \(error)")
        }
    }

    private func summarize(_ text: String) -> String {
        let normalized = text
            .replacingOccurrences(of: "\n", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return normalized.isEmpty ? "no output" : String(normalized.prefix(800))
    }
}
