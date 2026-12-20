import Foundation
import CoreFoundation

enum MacTheme: String, Sendable, Equatable {
    case light
    case dark

    var displayName: String {
        switch self {
        case .light: "Light"
        case .dark: "Dark"
        }
    }
}

enum ThemeReader {
    static func current(defaults: UserDefaults = .standard) -> MacTheme {
        // Read the current-user global preference directly for every system
        // notification. UserDefaults.standard can retain a process-local cached
        // value across an appearance change in a long-running LaunchAgent.
        let preference = CFPreferencesCopyValue(
            "AppleInterfaceStyle" as CFString,
            kCFPreferencesAnyApplication,
            kCFPreferencesCurrentUser,
            kCFPreferencesAnyHost
        )
        let style = preference as? String ?? defaults.string(forKey: "AppleInterfaceStyle")
        return style?.caseInsensitiveCompare("Dark") == .orderedSame ? .dark : .light
    }
}
