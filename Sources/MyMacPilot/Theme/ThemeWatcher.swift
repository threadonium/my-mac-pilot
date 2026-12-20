import Foundation

@MainActor
final class ThemeWatcher: NSObject {
    static let macOSAppearanceChanged = Notification.Name("AppleInterfaceThemeChangedNotification")

    private let center: NotificationCenter
    private let notificationName: Notification.Name
    private let readTheme: @MainActor @Sendable () -> MacTheme
    private let onThemeChanged: @MainActor @Sendable (MacTheme) -> Void
    private var isObserving = false

    init(
        center: NotificationCenter,
        notificationName: Notification.Name,
        readTheme: @escaping @MainActor @Sendable () -> MacTheme,
        onThemeChanged: @escaping @MainActor @Sendable (MacTheme) -> Void
    ) {
        self.center = center
        self.notificationName = notificationName
        self.readTheme = readTheme
        self.onThemeChanged = onThemeChanged
        super.init()
    }

    func start() {
        guard !isObserving else { return }
        center.addObserver(
            self,
            selector: #selector(appearanceDidChange(_:)),
            name: notificationName,
            object: nil
        )
        isObserving = true
    }

    func stop() {
        guard isObserving else { return }
        center.removeObserver(self, name: notificationName, object: nil)
        isObserving = false
    }

    @objc private func appearanceDidChange(_ notification: Notification) {
        // DistributedNotificationCenter posts appearance changes on the main
        // RunLoop. Keeping the selector on this MainActor type documents and
        // enforces that all theme reads and callbacks remain on that loop.
        onThemeChanged(readTheme())
    }

    deinit {
        center.removeObserver(self, name: notificationName, object: nil)
    }
}
