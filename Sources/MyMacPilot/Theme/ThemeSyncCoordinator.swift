import Foundation

actor ThemeSyncCoordinator {
    private let enabled: Bool
    private let service: ParallelsService
    private let logger: FileLogger

    private var pendingTheme: MacTheme?
    private var worker: Task<Void, Never>?

    init(enabled: Bool, service: ParallelsService, logger: FileLogger) {
        self.enabled = enabled
        self.service = service
        self.logger = logger
    }

    func submit(_ theme: MacTheme) {
        guard enabled else {
            Task { await logger.info("theme sync skipped because config.enabled is false") }
            return
        }

        pendingTheme = theme
        guard worker == nil else { return }

        worker = Task { [weak self] in
            await self?.drainPendingThemes()
        }
    }

    private func drainPendingThemes() async {
        while let theme = pendingTheme {
            pendingTheme = nil
            await service.sync(theme: theme)
        }
        worker = nil
    }
}
