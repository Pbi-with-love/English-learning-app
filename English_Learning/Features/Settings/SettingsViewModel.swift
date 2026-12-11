import Foundation
import Observation

/// View model managing user preferences, picker sheets, and destructive progress reset in Settings.
@MainActor
@Observable
final class SettingsViewModel {
    private let settings: AppSettings

    var isResetConfirmationPresented = false
    var isLanguagePickerPresented = false
    var isLevelPickerPresented = false

    let appVersion = "1.0.0"

    private enum Limits {
        static let minDailyNewCards = 5
        static let maxDailyNewCards = 50
        static let dailyNewCardsStep = 5

        static let minDailyReviewLimit = 20
        static let maxDailyReviewLimit = 300
        static let dailyReviewLimitStep = 10
    }

    init(settings: AppSettings) {
        self.settings = settings
    }

    var pair: LanguagePair {
        settings.pair
    }

    var pairBadgeText: String {
        "\(settings.pair.source.code) → \(settings.pair.target.code)"
    }

    var level: CEFRLevel {
        settings.level
    }

    var dailyNewCards: Int {
        settings.dailyNewCards
    }

    var canDecrementDailyNewCards: Bool {
        settings.dailyNewCards > Limits.minDailyNewCards
    }

    var canIncrementDailyNewCards: Bool {
        settings.dailyNewCards < Limits.maxDailyNewCards
    }

    var dailyReviewLimit: Int {
        settings.dailyReviewLimit
    }

    var canDecrementDailyReviewLimit: Bool {
        settings.dailyReviewLimit > Limits.minDailyReviewLimit
    }

    var canIncrementDailyReviewLimit: Bool {
        settings.dailyReviewLimit < Limits.maxDailyReviewLimit
    }

    var autoPlayAudio: Bool {
        get { settings.autoPlayAudio }
        set { settings.autoPlayAudio = newValue }
    }

    var speechSpeed: SpeechSpeed {
        settings.speechSpeed
    }

    var dailyReminderTime: Date {
        get { settings.dailyReminderTime }
        set { settings.dailyReminderTime = newValue }
    }

    var appearance: AppAppearance {
        settings.appearance
    }

    func updatePair(_ pair: LanguagePair) {
        settings.pair = pair
    }

    func updateLevel(_ level: CEFRLevel) {
        settings.level = level
    }

    func updateAppearance(_ appearance: AppAppearance) {
        settings.appearance = appearance
    }

    func updateSpeechSpeed(_ speed: SpeechSpeed) {
        settings.speechSpeed = speed
    }

    func decrementDailyNewCards() {
        settings.dailyNewCards = max(Limits.minDailyNewCards, settings.dailyNewCards - Limits.dailyNewCardsStep)
    }

    func incrementDailyNewCards() {
        settings.dailyNewCards = min(Limits.maxDailyNewCards, settings.dailyNewCards + Limits.dailyNewCardsStep)
    }

    func decrementDailyReviewLimit() {
        settings.dailyReviewLimit = max(Limits.minDailyReviewLimit, settings.dailyReviewLimit - Limits.dailyReviewLimitStep)
    }

    func incrementDailyReviewLimit() {
        settings.dailyReviewLimit = min(Limits.maxDailyReviewLimit, settings.dailyReviewLimit + Limits.dailyReviewLimitStep)
    }

    func requestResetProgress() {
        isResetConfirmationPresented = true
    }

    func cancelResetProgress() {
        isResetConfirmationPresented = false
    }

    func confirmResetProgress() {
        settings.hasOnboarded = false
        isResetConfirmationPresented = false
    }
}
