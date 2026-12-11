import SwiftUI

/// Screen 1 of onboarding: NordicLingo brand mark, Hei!/Hi! speech bubbles, pitch copy, and Get started CTA.
struct OnboardingWelcomeView: View {
    let onGetStarted: () -> Void

    var body: some View {
        VStack(spacing: AppSpacing.xl) {
            brandHeader

            Spacer(minLength: AppSpacing.lg)

            heroIllustration

            pitchCopy

            Spacer(minLength: AppSpacing.lg)

            PrimaryButton(title: "Get started", action: onGetStarted)
                .accessibilityIdentifier("onboarding.startButton")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.top, AppSpacing.xxl)
        .padding(.bottom, AppSpacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(onboardingBackground)
    }

    private var brandHeader: some View {
        HStack(spacing: AppSpacing.sm) {
            ZStack {
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(
                        LinearGradient(
                            colors: [AppColors.nordicBlue, AppColors.nordicTeal],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)
                    .cardShadow()

                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(AppTypography.headlineMd)
                    .foregroundStyle(.white)
            }
            .accessibilityHidden(true)

            Text("NordicLingo")
                .font(AppTypography.headlineMd)
                .foregroundStyle(AppColors.onSurface)
        }
    }

    private var heroIllustration: some View {
        VStack(spacing: AppSpacing.md) {
            HStack {
                finnishBubble
                Spacer(minLength: AppSpacing.xl)
            }

            HStack {
                Spacer(minLength: AppSpacing.xl)
                englishBubble
            }
        }
        .frame(maxWidth: 280)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Hei in Finnish, Hi in English")
    }

    private var finnishBubble: some View {
        HStack(spacing: AppSpacing.sm) {
            Text("Hei!")
                .font(AppTypography.displayLgMobile)
                .foregroundStyle(.white)

            Text("FI")
                .font(AppTypography.monoSm)
                .foregroundStyle(AppColors.onPrimaryContainer)
                .padding(.horizontal, AppSpacing.sm)
                .padding(.vertical, AppSpacing.xs)
                .background(Capsule().fill(AppColors.primaryContainer))
        }
        .padding(.horizontal, AppSpacing.xl)
        .padding(.vertical, AppSpacing.lg)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: AppRadius.xl,
                bottomLeadingRadius: AppRadius.sm,
                bottomTrailingRadius: AppRadius.xl,
                topTrailingRadius: AppRadius.xl
            )
            .fill(
                LinearGradient(
                    colors: [AppColors.nordicBlue, AppColors.nordicSky, AppColors.nordicTeal],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cardShadow()
        )
    }

    private var englishBubble: some View {
        HStack(spacing: AppSpacing.sm) {
            Text("EN")
                .font(AppTypography.monoSm)
                .foregroundStyle(AppColors.secondary)
                .padding(.horizontal, AppSpacing.sm)
                .padding(.vertical, AppSpacing.xs)
                .background(Capsule().fill(AppColors.surfaceContainerLowest))

            Text("Hi!")
                .font(AppTypography.displayLgMobile)
                .foregroundStyle(AppColors.onSecondaryContainer)
        }
        .padding(.horizontal, AppSpacing.xl)
        .padding(.vertical, AppSpacing.lg)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: AppRadius.xl,
                bottomLeadingRadius: AppRadius.xl,
                bottomTrailingRadius: AppRadius.sm,
                topTrailingRadius: AppRadius.xl
            )
            .fill(
                LinearGradient(
                    colors: [AppColors.secondaryContainer, AppColors.tertiaryContainer],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cardShadow()
        )
        .overlay(
            UnevenRoundedRectangle(
                topLeadingRadius: AppRadius.xl,
                bottomLeadingRadius: AppRadius.xl,
                bottomTrailingRadius: AppRadius.sm,
                topTrailingRadius: AppRadius.xl
            )
            .stroke(AppColors.warmYellow.opacity(0.45), lineWidth: 1)
        )
    }

    private var pitchCopy: some View {
        VStack(spacing: AppSpacing.sm) {
            Text("Learn English or Finnish, a few minutes a day.")
                .font(AppTypography.headlineLg)
                .foregroundStyle(AppColors.onSurface)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text("Short roleplays, smart flashcards, and calm reading practice. No account needed.")
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: 300)
    }

    private var onboardingBackground: some View {
        LinearGradient(
            colors: [AppColors.surfaceContainerLow, AppColors.surface],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

#Preview("Light") {
    OnboardingWelcomeView {}
        .frame(width: 393, height: 852)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    OnboardingWelcomeView {}
        .frame(width: 393, height: 852)
        .preferredColorScheme(.dark)
}
