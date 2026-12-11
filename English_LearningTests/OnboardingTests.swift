import Foundation
import Testing
@testable import English_Learning

@MainActor
struct OnboardingTests {

    @Test func continueAndStartEnabledStatesFollowSelections() {
        let viewModel = OnboardingViewModel()

        #expect(viewModel.step == .welcome)
        #expect(viewModel.canContinueFromDirection == false)
        #expect(viewModel.canStartLearning == false)

        viewModel.getStarted()
        #expect(viewModel.step == .direction)
        #expect(viewModel.canContinueFromDirection == false)

        // Continuing without a selection stays on the direction step.
        viewModel.continueToLevel()
        #expect(viewModel.step == .direction)

        let enToFi = LanguagePair(source: .en, target: .fi)
        viewModel.selectPair(enToFi)
        #expect(viewModel.canContinueFromDirection == true)

        viewModel.continueToLevel()
        #expect(viewModel.step == .level)
        #expect(viewModel.canStartLearning == false)

        viewModel.selectLevel(.b1)
        #expect(viewModel.canStartLearning == true)
    }

    @Test func backNavigationReturnsToPreviousStep() {
        let viewModel = OnboardingViewModel()
        viewModel.getStarted()
        viewModel.selectPair(LanguagePair(source: .en, target: .fi))
        viewModel.continueToLevel()
        #expect(viewModel.step == .level)

        viewModel.goBack()
        #expect(viewModel.step == .direction)

        viewModel.goBack()
        #expect(viewModel.step == .welcome)

        // Going back on welcome is a no-op.
        viewModel.goBack()
        #expect(viewModel.step == .welcome)
    }

    @Test func levelTitleFollowsChosenTargetLanguage() {
        let viewModel = OnboardingViewModel()

        viewModel.selectPair(LanguagePair(source: .en, target: .fi))
        #expect(viewModel.levelScreenTitle == "How well do you know Finnish?")

        viewModel.selectPair(LanguagePair(source: .fi, target: .en))
        #expect(viewModel.levelScreenTitle == "How well do you know English?")
    }

    @Test func finishingWritesPairLevelAndHasOnboarded() {
        let settings = AppSettings.isolated(
            pair: LanguagePair(source: .en, target: .fi),
            level: .a1,
            hasOnboarded: false
        )
        let viewModel = OnboardingViewModel()

        // Cannot finish before selecting both pair and level.
        #expect(viewModel.finish(into: settings) == false)
        #expect(settings.hasOnboarded == false)

        let fiToEn = LanguagePair(source: .fi, target: .en)
        viewModel.selectPair(fiToEn)
        #expect(viewModel.finish(into: settings) == false)
        #expect(settings.hasOnboarded == false)

        viewModel.selectLevel(.b2)
        #expect(viewModel.finish(into: settings) == true)
        #expect(settings.pair == fiToEn)
        #expect(settings.level == .b2)
        #expect(settings.hasOnboarded == true)
    }

    @Test func launchArgumentsHandleSkipResetAndOpenSettings() {
        let defaultOptions = OnboardingLaunchOptions(arguments: ["English_Learning"])
        #expect(defaultOptions.resetOnboarding == false)
        #expect(defaultOptions.skipOnboarding == false)
        #expect(defaultOptions.openSettings == false)
        #expect(defaultOptions.shouldShowOnboarding(storedHasOnboarded: false) == true)
        #expect(defaultOptions.shouldShowOnboarding(storedHasOnboarded: true) == false)
        #expect(defaultOptions.resolvedStoredHasOnboarded(current: false) == false)
        #expect(defaultOptions.resolvedStoredHasOnboarded(current: true) == true)

        // -skipOnboarding skips onboarding without modifying the persisted flag.
        let skipOptions = OnboardingLaunchOptions(arguments: ["English_Learning", "-skipOnboarding"])
        #expect(skipOptions.skipOnboarding == true)
        #expect(skipOptions.shouldShowOnboarding(storedHasOnboarded: false) == false)
        #expect(skipOptions.resolvedStoredHasOnboarded(current: false) == false)

        // -resetOnboarding clears the persisted flag and shows onboarding.
        let resetOptions = OnboardingLaunchOptions(arguments: ["English_Learning", "-resetOnboarding"])
        #expect(resetOptions.resetOnboarding == true)
        #expect(resetOptions.resolvedStoredHasOnboarded(current: true) == false)
        #expect(resetOptions.shouldShowOnboarding(storedHasOnboarded: true) == true)

        // -openSettings requests the Settings sheet at launch.
        let settingsOptions = OnboardingLaunchOptions(arguments: ["English_Learning", "-skipOnboarding", "-openSettings"])
        #expect(settingsOptions.openSettings == true)
        #expect(settingsOptions.shouldShowOnboarding(storedHasOnboarded: false) == false)
    }
}
