import SwiftUI

/// Screen 2 of onboarding: choose whether to learn Finnish (from English) or English (from Finnish).
struct OnboardingDirectionView: View {
    let selectedPair: LanguagePair?
    let canContinue: Bool
    let onSelectPair: (LanguagePair) -> Void
    let onBack: () -> Void
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xl) {
            OnboardingStepHeader(progress: 0.5, onBack: onBack)

            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text("What do you want to learn?")
                    .font(AppTypography.displayLgMobile)
                    .foregroundStyle(AppColors.onSurface)
                    .fixedSize(horizontal: false, vertical: true)

                Text("App labels will appear in your known language.")
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }

            LanguageDirectionSelectionList(
                selectedPair: selectedPair,
                identifierPrefix: "onboarding.direction",
                onSelect: onSelectPair
            )

            Spacer(minLength: AppSpacing.lg)

            PrimaryButton(title: "Continue", action: onContinue)
                .disabled(!canContinue)
                .accessibilityIdentifier("onboarding.continueButton")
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

/// Shared top bar with a 44pt back button and step progress pill for onboarding steps.
struct OnboardingStepHeader: View {
    let progress: Double
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            IconButton(
                systemImage: "arrow.backward",
                accessibilityLabel: "Go back",
                action: onBack
            )
            .accessibilityIdentifier("onboarding.backButton")

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppColors.surfaceContainerHighest)
                        .frame(height: 8)

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [AppColors.nordicBlue, AppColors.nordicTeal],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: max(0, proxy.size.width * progress), height: 8)
                }
            }
            .frame(height: 8)
            .accessibilityHidden(true)
        }
    }
}

#Preview("Light") {
    OnboardingDirectionView(
        selectedPair: LanguagePair(source: .en, target: .fi),
        canContinue: true,
        onSelectPair: { _ in },
        onBack: {},
        onContinue: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    OnboardingDirectionView(
        selectedPair: nil,
        canContinue: false,
        onSelectPair: { _ in },
        onBack: {},
        onContinue: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.dark)
}
