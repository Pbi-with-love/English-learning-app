import SwiftUI

/// Container orchestrating the 3-screen onboarding flow and persisting choices into `AppSettings`.
@MainActor
struct OnboardingRootView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewModel: OnboardingViewModel

    init(viewModel: OnboardingViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? OnboardingViewModel())
    }

    var body: some View {
        Group {
            switch viewModel.step {
            case .welcome:
                OnboardingWelcomeView {
                    withStepAnimation {
                        viewModel.getStarted()
                    }
                }
            case .direction:
                OnboardingDirectionView(
                    selectedPair: viewModel.selectedPair,
                    canContinue: viewModel.canContinueFromDirection,
                    onSelectPair: { pair in
                        withTapAnimation {
                            viewModel.selectPair(pair)
                        }
                    },
                    onBack: {
                        withStepAnimation {
                            viewModel.goBack()
                        }
                    },
                    onContinue: {
                        withStepAnimation {
                            viewModel.continueToLevel()
                        }
                    }
                )
            case .level:
                OnboardingLevelView(
                    title: viewModel.levelScreenTitle,
                    selectedLevel: viewModel.selectedLevel,
                    canStart: viewModel.canStartLearning,
                    onSelectLevel: { level in
                        withTapAnimation {
                            viewModel.selectLevel(level)
                        }
                    },
                    onBack: {
                        withStepAnimation {
                            viewModel.goBack()
                        }
                    },
                    onStartLearning: {
                        viewModel.finish(into: settings)
                    }
                )
            }
        }
        .frame(width: 393, height: 852)
        .background(AppColors.surface)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("root.onboarding")
    }

    private func withStepAnimation(_ body: () -> Void) {
        withAnimation(AppMotion.sheetEnter(reduceMotion: reduceMotion)) {
            body()
        }
    }

    private func withTapAnimation(_ body: () -> Void) {
        withAnimation(AppMotion.tapFeedback(reduceMotion: reduceMotion)) {
            body()
        }
    }
}

#Preview("Light") {
    OnboardingRootView()
        .environment(AppSettings.isolated())
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    OnboardingRootView()
        .environment(AppSettings.isolated())
        .preferredColorScheme(.dark)
}
