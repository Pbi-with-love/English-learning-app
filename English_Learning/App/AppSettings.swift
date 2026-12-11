import SwiftUI

/// Observable user preferences shared across tabs during the UI-only phase.
@MainActor
@Observable
final class AppSettings {
    var pair: LanguagePair = MockData.defaultPair
    var level: CEFRLevel = .a2
}

/// Environment key providing the action to present the settings sheet from any feature root.
struct OpenSettingsKey: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    var openSettings: () -> Void {
        get { self[OpenSettingsKey.self] }
        set { self[OpenSettingsKey.self] = newValue }
    }
}
