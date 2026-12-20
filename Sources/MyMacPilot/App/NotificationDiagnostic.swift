import Foundation

@MainActor
final class NotificationDiagnostic: NSObject {
    private static let notificationName = Notification.Name("MyMacPilotDiagnosticAppearanceChanged")

    private let center = DistributedNotificationCenter.default()
    private var simulatedTheme = MacTheme.light
    private var callbackCount = 0
    private var watcher: ThemeWatcher?
    private var timers: [Timer] = []

    func run() {
        watcher = ThemeWatcher(
            center: center,
            notificationName: Self.notificationName,
            readTheme: { [unowned self] in simulatedTheme },
            onThemeChanged: { [unowned self] theme in
                callbackCount += 1
                print("DIAGNOSTIC callback \(callbackCount): \(theme.rawValue)")
            }
        )
        watcher?.start()

        schedule(after: 0.15, selector: #selector(postDark))
        schedule(after: 0.45, selector: #selector(postLight))
        schedule(after: 0.80, selector: #selector(finish))
    }

    private func schedule(after delay: TimeInterval, selector: Selector) {
        let timer = Timer(timeInterval: delay, target: self, selector: selector, userInfo: nil, repeats: false)
        timers.append(timer)
        RunLoop.main.add(timer, forMode: .common)
    }

    @objc private func postDark() {
        simulatedTheme = .dark
        center.post(name: Self.notificationName, object: nil)
    }

    @objc private func postLight() {
        simulatedTheme = .light
        center.post(name: Self.notificationName, object: nil)
    }

    @objc private func finish() {
        guard callbackCount == 2 else {
            fputs("DIAGNOSTIC FAILED: expected 2 callbacks, got \(callbackCount)\n", stderr)
            Foundation.exit(EXIT_FAILURE)
        }
        print("DIAGNOSTIC PASSED: Release observer remained alive for both notifications")
        Foundation.exit(EXIT_SUCCESS)
    }
}
