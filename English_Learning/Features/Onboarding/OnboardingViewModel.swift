import Foundation
import Observation

/// Active step in the 3-screen onboarding flow.
enum OnboardingStep: Hashable, Sendable {
    case welcome
    case direction
    case level
}

/// View model coordinating onboarding navigation, selection state, and completion persistence.
@MainActor
@Observable
final class OnboardingViewModel {
    private(set) var step: OnboardingStep
    private(set) var selectedPair: LanguagePair?
    private(set) var selectedLevel: CEFRLevel?

    init(
        step: OnboardingStep = .welcome,
        selectedPair: LanguagePair? = nil,
        selectedLevel: CEFRLevel? = nil
    ) {
        self.step = step
        self.selectedPair = selectedPair
        self.selectedLevel = selectedLevel
    }

    var canContinueFromDirection: Bool {
        selectedPair != nil
    }

    var canStartLearning: Bool {
        selectedPair != nil && selectedLevel != nil
    }

    var levelScreenTitle: String {
        let targetName = selectedPair?.targetLabel ?? Language.fi.displayName
        return "How well do you know \(targetName)?"
    }

    func getStarted() {
        step = .direction
    }

    func selectPair(_ pair: LanguagePair) {
        selectedPair = pair
    }

    func continueToLevel() {
        guard canContinueFromDirection else { return }
        step = .level
    }

    func selectLevel(_ level: CEFRLevel) {
        selectedLevel = level
    }

    func goBack() {
        switch step {
        case .welcome:
            break
        case .direction:
            step = .welcome
        case .level:
            step = .direction
        }
    }

    @discardableResult
    func finish(into settings: AppSettings) -> Bool {
        guard let selectedPair, let selectedLevel else {
            return false
        }
        settings.pair = selectedPair
        settings.level = selectedLevel
        settings.hasOnboarded = true
        return true
    }
}
