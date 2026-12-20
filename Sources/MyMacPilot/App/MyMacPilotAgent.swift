import Foundation

@MainActor
final class MyMacPilotAgent {
    private let config: AppConfig
    private let logger: FileLogger
    private let coordinator: ThemeSyncCoordinator
    private let watcher: ThemeWatcher

    init(environment: [String: String] = ProcessInfo.processInfo.environment) throws {
        let paths = AppPaths(environment: environment)
        let config = try ConfigStore(configURL: paths.configURL).loadOrCreate()
        let logger = try FileLogger(logURL: paths.logURL)

        let runner = ProcessRunner()
        let parallels = ParallelsService(
            config: config,
            runner: runner,
            logger: logger,
            environment: environment
        )
        let coordinator = ThemeSyncCoordinator(
            enabled: config.enabled,
            service: parallels,
            logger: logger
        )

        self.config = config
        self.logger = logger
        self.coordinator = coordinator
        self.watcher = ThemeWatcher(
            center: DistributedNotificationCenter.default(),
            notificationName: ThemeWatcher.macOSAppearanceChanged,
            readTheme: { ThemeReader.current() },
            onThemeChanged: { theme in
                Task {
                    await logger.info("theme changed: macOS is now \(theme.displayName)")
                    await coordinator.submit(theme)
                }
            }
        )
    }

    func start() {
        let currentTheme = ThemeReader.current()
        watcher.start()

        Task {
            await logger.info("MyMacPilot started (vm=\(config.vmName), enabled=\(config.enabled))")
            await logger.info("current macOS theme: \(currentTheme.displayName)")
            await coordinator.submit(currentTheme)
        }
    }
}
