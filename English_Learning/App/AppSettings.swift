import Foundation
import SwiftUI

/// App-wide appearance preference overriding or following the system color scheme.
enum AppAppearance: String, CaseIterable, Hashable, Codable, Sendable, Identifiable {
    case system
    case light
    case dark

    var id: Self { self }

    var label: String {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

/// Speech playback rate preference for TTS audio.
enum SpeechSpeed: String, CaseIterable, Hashable, Codable, Sendable, Identifiable {
    case slow
    case normal

    var id: Self { self }

    var label: String {
        switch self {
        case .slow: "Slow"
        case .normal: "Normal"
        }
    }
}

/// Parsed command-line launch flags controlling onboarding and settings presentation.
struct OnboardingLaunchOptions: Sendable, Equatable {
    let resetOnboarding: Bool
    let skipOnboarding: Bool
    let openSettings: Bool

    init(arguments: [String] = CommandLine.arguments) {
        self.resetOnboarding = arguments.contains("-resetOnboarding")
        self.skipOnboarding = arguments.contains("-skipOnboarding")
        self.openSettings = arguments.contains("-openSettings")
    }

    /// Resolves the persisted `hasOnboarded` value on launch without mutating it for `-skipOnboarding`.
    func resolvedStoredHasOnboarded(current: Bool) -> Bool {
        if resetOnboarding {
            return false
        }
        return current
    }

    /// Returns whether onboarding should be shown given the stored `hasOnboarded` flag.
    func shouldShowOnboarding(storedHasOnboarded: Bool) -> Bool {
        if skipOnboarding {
            return false
        }
        return !resolvedStoredHasOnboarded(current: storedHasOnboarded)
    }
}

/// Shared observable backing store for `AppSettings`.
@MainActor
@Observable
final class AppSettingsStore {
    static let shared = AppSettingsStore(userDefaults: .standard)

    var pair: LanguagePair
    var level: CEFRLevel
    var hasOnboarded: Bool {
        didSet {
            userDefaults?.set(hasOnboarded, forKey: AppSettings.hasOnboardedStorageKey)
        }
    }
    var appearance: AppAppearance
    var dailyNewCards: Int
    var dailyReviewLimit: Int
    var autoPlayAudio: Bool
    var speechSpeed: SpeechSpeed
    var dailyReminderTime: Date

    private let userDefaults: UserDefaults?

    init(
        pair: LanguagePair = MockData.defaultPair,
        level: CEFRLevel = .a2,
        hasOnboarded: Bool? = nil,
        appearance: AppAppearance = .system,
        dailyNewCards: Int = 10,
        dailyReviewLimit: Int = 100,
        autoPlayAudio: Bool = true,
        speechSpeed: SpeechSpeed = .normal,
        dailyReminderTime: Date? = nil,
        userDefaults: UserDefaults? = nil
    ) {
        self.userDefaults = userDefaults
        self.pair = pair
        self.level = level
        if let hasOnboarded {
            self.hasOnboarded = hasOnboarded
        } else if let userDefaults {
            self.hasOnboarded = userDefaults.bool(forKey: AppSettings.hasOnboardedStorageKey)
        } else {
            self.hasOnboarded = false
        }
        self.appearance = appearance
        self.dailyNewCards = dailyNewCards
        self.dailyReviewLimit = dailyReviewLimit
        self.autoPlayAudio = autoPlayAudio
        self.speechSpeed = speechSpeed
        self.dailyReminderTime = dailyReminderTime ?? Self.defaultReminderDate()
    }

    private static func defaultReminderDate() -> Date {
        var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        components.hour = 9
        components.minute = 0
        return Calendar.current.date(from: components) ?? Date()
    }
}

/// Observable user preferences shared across tabs and onboarding.
@MainActor
@Observable
final class AppSettings {
    static let hasOnboardedStorageKey = "hasOnboarded"

    private let store: AppSettingsStore

    var pair: LanguagePair {
        get { store.pair }
        set { store.pair = newValue }
    }

    var level: CEFRLevel {
        get { store.level }
        set { store.level = newValue }
    }

    var hasOnboarded: Bool {
        get { store.hasOnboarded }
        set { store.hasOnboarded = newValue }
    }

    var appearance: AppAppearance {
        get { store.appearance }
        set { store.appearance = newValue }
    }

    var dailyNewCards: Int {
        get { store.dailyNewCards }
        set { store.dailyNewCards = newValue }
    }

    var dailyReviewLimit: Int {
        get { store.dailyReviewLimit }
        set { store.dailyReviewLimit = newValue }
    }

    var autoPlayAudio: Bool {
        get { store.autoPlayAudio }
        set { store.autoPlayAudio = newValue }
    }

    var speechSpeed: SpeechSpeed {
        get { store.speechSpeed }
        set { store.speechSpeed = newValue }
    }

    var dailyReminderTime: Date {
        get { store.dailyReminderTime }
        set { store.dailyReminderTime = newValue }
    }

    /// Creates a view into the shared app-wide settings store.
    init() {
        self.store = .shared
    }

    private init(store: AppSettingsStore) {
        self.store = store
    }

    /// Creates an isolated in-memory settings instance for unit tests and SwiftUI previews.
    static func isolated(
        pair: LanguagePair = MockData.defaultPair,
        level: CEFRLevel = .a2,
        hasOnboarded: Bool = false,
        appearance: AppAppearance = .system
    ) -> AppSettings {
        let store = AppSettingsStore(
            pair: pair,
            level: level,
            hasOnboarded: hasOnboarded,
            appearance: appearance,
            userDefaults: nil
        )
        return AppSettings(store: store)
    }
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
