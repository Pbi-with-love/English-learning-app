import SwiftUI
import Testing
@testable import English_Learning

@MainActor
struct OnboardingFlowTests {

    @Test func fullOnboardingFlowUpdatesAppSettings() {
        let settings = AppSettings.isolated(
            pair: LanguagePair(source: .en, target: .fi),
            level: .a2,
            hasOnboarded: false
        )
        let onboarding = OnboardingViewModel()

        // Step 1: Welcome -> Direction
        #expect(onboarding.step == .welcome)
        onboarding.getStarted()
        #expect(onboarding.step == .direction)

        // Step 2: Select fi->en -> Level
        let fiToEn = LanguagePair(source: .fi, target: .en)
        onboarding.selectPair(fiToEn)
        onboarding.continueToLevel()
        #expect(onboarding.step == .level)
        #expect(onboarding.levelScreenTitle == "How well do you know English?")

        // Step 3: Select B1 -> Finish
        onboarding.selectLevel(.b1)
        let completed = onboarding.finish(into: settings)
        #expect(completed == true)
        #expect(settings.pair == fiToEn)
        #expect(settings.level == .b1)
        #expect(settings.hasOnboarded == true)
    }

    @Test func settingsChangesLevelAndPairInSharedAppSettings() {
        let settings = AppSettings.isolated(
            pair: LanguagePair(source: .en, target: .fi),
            level: .a2,
            hasOnboarded: true
        )
        let settingsVM = SettingsViewModel(settings: settings)

        settingsVM.updateLevel(.b1)
        #expect(settings.level == .b1)

        let fiToEn = LanguagePair(source: .fi, target: .en)
        settingsVM.updatePair(fiToEn)
        #expect(settings.pair == fiToEn)
    }

    @Test func appearanceMapsToExpectedColorSchemeAndUpdatesAppSettings() {
        #expect(AppAppearance.system.colorScheme == nil)
        #expect(AppAppearance.light.colorScheme == .light)
        #expect(AppAppearance.dark.colorScheme == .dark)

        let settings = AppSettings.isolated(appearance: .system)
        let settingsVM = SettingsViewModel(settings: settings)

        settingsVM.updateAppearance(.dark)
        #expect(settings.appearance == .dark)
        #expect(settings.appearance.colorScheme == .dark)

        settingsVM.updateAppearance(.light)
        #expect(settings.appearance == .light)
        #expect(settings.appearance.colorScheme == .light)

        settingsVM.updateAppearance(.system)
        #expect(settings.appearance == .system)
        #expect(settings.appearance.colorScheme == nil)
    }

    @Test func resetAllProgressRequiresConfirmationAndResetsOnboardingFlagOnly() {
        let settings = AppSettings.isolated(
            pair: LanguagePair(source: .fi, target: .en),
            level: .b1,
            hasOnboarded: true
        )
        let settingsVM = SettingsViewModel(settings: settings)

        settingsVM.requestResetProgress()
        #expect(settingsVM.isResetConfirmationPresented == true)
        #expect(settings.hasOnboarded == true)

        settingsVM.cancelResetProgress()
        #expect(settingsVM.isResetConfirmationPresented == false)
        #expect(settings.hasOnboarded == true)

        settingsVM.requestResetProgress()
        settingsVM.confirmResetProgress()
        #expect(settingsVM.isResetConfirmationPresented == false)
        #expect(settings.hasOnboarded == false)
    }
}
