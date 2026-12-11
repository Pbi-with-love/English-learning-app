import SwiftUI

/// Placeholder root view for the Speak (Say it better demo) tab; replaced in Spec 005.
struct SpeakRootView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.openSettings) private var openSettings

    private enum Metrics {
        static let badgeSize: CGFloat = 44
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                header

                CardContainer {
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        HStack(spacing: AppSpacing.md) {
                            ZStack {
                                RoundedRectangle(cornerRadius: AppRadius.md)
                                    .fill(AppColors.secondaryContainer)
                                    .frame(width: Metrics.badgeSize, height: Metrics.badgeSize)

                                Image(systemName: "mic")
                                    .font(AppTypography.titleMd)
                                    .foregroundStyle(AppColors.onSecondaryContainer)
                            }
                            .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                                Text("Say it better")
                                    .font(AppTypography.titleMd)
                                    .foregroundStyle(AppColors.onSurface)

                                Text("Practise natural \(settings.pair.targetLabel) phrasing")
                                    .font(AppTypography.bodySm)
                                    .foregroundStyle(AppColors.onSurfaceVariant)
                            }
                        }

                        Text("Record or type a short answer to see a more natural phrasing and up to three focused suggestions.")
                            .font(AppTypography.bodyMd)
                            .foregroundStyle(AppColors.onSurfaceVariant)

                        HStack(spacing: AppSpacing.sm) {
                            Chip(text: "Demo", style: .warning)
                            Chip(text: settings.level.code, style: .level)
                        }
                    }
                }
            }
            .padding(.horizontal, AppSpacing.lg)
            .padding(.top, AppSpacing.lg)
            .padding(.bottom, AppSpacing.xxl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.surface)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("root.speak")
    }

    private var header: some View {
        HStack(spacing: AppSpacing.sm) {
            Text("Speak")
                .font(AppTypography.displayLgMobile)
                .foregroundStyle(AppColors.onSurface)

            Chip(text: "Demo", style: .warning)

            Spacer()

            IconButton(
                systemImage: "gearshape",
                accessibilityLabel: "Settings",
                action: openSettings
            )
            .accessibilityIdentifier("speak.settingsButton")
        }
    }
}

#Preview("Light") {
    SpeakRootView()
        .environment(AppSettings())
        .frame(width: 393, height: 760)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SpeakRootView()
        .environment(AppSettings())
        .frame(width: 393, height: 760)
        .preferredColorScheme(.dark)
}
