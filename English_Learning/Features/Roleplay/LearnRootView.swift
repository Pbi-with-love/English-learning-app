import SwiftUI

/// Placeholder root view for the Learn (Roleplay path) tab; replaced in Spec 004.
struct LearnRootView: View {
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
                                    .fill(AppColors.primaryContainer)
                                    .frame(width: Metrics.badgeSize, height: Metrics.badgeSize)

                                Image(systemName: "point.topleft.down.to.point.bottomright.curvepath")
                                    .font(AppTypography.titleMd)
                                    .foregroundStyle(AppColors.primary)
                            }
                            .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                                Text("Guided roleplay path")
                                    .font(AppTypography.titleMd)
                                    .foregroundStyle(AppColors.onSurface)

                                Text("\(settings.pair.sourceLabel) → \(settings.pair.targetLabel)")
                                    .font(AppTypography.bodySm)
                                    .foregroundStyle(AppColors.onSurfaceVariant)
                            }
                        }

                        Text("Step-by-step everyday dialogues and quick practice turns will appear here.")
                            .font(AppTypography.bodyMd)
                            .foregroundStyle(AppColors.onSurfaceVariant)

                        HStack(spacing: AppSpacing.sm) {
                            Chip(text: settings.level.code, style: .level)
                            Chip(text: settings.pair.shortLabel, style: .neutral)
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
        .accessibilityIdentifier("root.learn")
    }

    private var header: some View {
        HStack(spacing: AppSpacing.sm) {
            Text("Learn")
                .font(AppTypography.displayLgMobile)
                .foregroundStyle(AppColors.onSurface)

            Chip(text: settings.level.code, style: .level)

            Spacer()

            IconButton(
                systemImage: "gearshape",
                accessibilityLabel: "Settings",
                action: openSettings
            )
            .accessibilityIdentifier("learn.settingsButton")
        }
    }
}

#Preview("Light") {
    LearnRootView()
        .environment(AppSettings())
        .frame(width: 393, height: 760)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    LearnRootView()
        .environment(AppSettings())
        .frame(width: 393, height: 760)
        .preferredColorScheme(.dark)
}
