import SwiftUI

/// Screen 3 of onboarding: choose starting CEFR proficiency level (A1–C1).
struct OnboardingLevelView: View {
    let title: String
    let selectedLevel: CEFRLevel?
    let canStart: Bool
    let onSelectLevel: (CEFRLevel) -> Void
    let onBack: () -> Void
    let onStartLearning: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            OnboardingStepHeader(progress: 1.0, onBack: onBack)

            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    VStack(alignment: .leading, spacing: AppSpacing.xs) {
                        Text(title)
                            .font(AppTypography.displayLgMobile)
                            .foregroundStyle(AppColors.onSurface)
                            .fixedSize(horizontal: false, vertical: true)

                        Text("You can change this later in Settings.")
                            .font(AppTypography.bodySm)
                            .foregroundStyle(AppColors.onSurfaceVariant)
                    }

                    CEFRLevelSelectionList(
                        selectedLevel: selectedLevel,
                        identifierPrefix: "onboarding.level",
                        onSelect: onSelectLevel
                    )
                }
                .padding(.top, AppSpacing.xs)
                .padding(.bottom, AppSpacing.md)
            }
            .scrollIndicators(.hidden)

            PrimaryButton(title: "Start learning", action: onStartLearning)
                .disabled(!canStart)
                .accessibilityIdentifier("onboarding.finishButton")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.top, AppSpacing.md)
        .padding(.bottom, AppSpacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [AppColors.surfaceContainerLow, AppColors.surface],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}

#Preview("Light") {
    OnboardingLevelView(
        title: "How well do you know Finnish?",
        selectedLevel: .a2,
        canStart: true,
        onSelectLevel: { _ in },
        onBack: {},
        onStartLearning: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    OnboardingLevelView(
        title: "How well do you know English?",
        selectedLevel: nil,
        canStart: false,
        onSelectLevel: { _ in },
        onBack: {},
        onStartLearning: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.dark)
}
