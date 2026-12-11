import SwiftUI

/// Placeholder onboarding view; not presented until Spec 002.
struct OnboardingRootView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xl) {
            Spacer()

            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                Chip(text: "EN ↔ FI", style: .level)

                Text("Welcome to NordicLingo")
                    .font(AppTypography.displayLg)
                    .foregroundStyle(AppColors.onSurface)

                Text("Calm, focused practice for everyday English and Finnish.")
                    .font(AppTypography.bodyLg)
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }

            CardContainer {
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("Onboarding setup")
                        .font(AppTypography.titleMd)
                        .foregroundStyle(AppColors.onSurface)

                    Text("Choose your learning direction and CEFR level here in a future update.")
                        .font(AppTypography.bodyMd)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }
            }

            Spacer()

            PrimaryButton(title: "Get started") {}
                .accessibilityIdentifier("onboarding.startButton")
        }
        .padding(AppSpacing.lg)
        .frame(width: 393, height: 852)
        .background(AppColors.surface)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("root.onboarding")
    }
}

#Preview("Light") {
    OnboardingRootView()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    OnboardingRootView()
        .preferredColorScheme(.dark)
}
