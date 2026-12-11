import SwiftUI

/// Placeholder root view for the Read (Example paragraphs) tab; replaced in Spec 003.
struct ReadRootView: View {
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
                                    .fill(AppColors.tealTint)
                                    .frame(width: Metrics.badgeSize, height: Metrics.badgeSize)

                                Image(systemName: "book")
                                    .font(AppTypography.titleMd)
                                    .foregroundStyle(AppColors.nordicTeal)
                            }
                            .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                                Text("Example paragraphs")
                                    .font(AppTypography.titleMd)
                                    .foregroundStyle(AppColors.onSurface)

                                Text("CEFR \(settings.level.code) · \(settings.pair.targetLabel) reading")
                                    .font(AppTypography.bodySm)
                                    .foregroundStyle(AppColors.onSurfaceVariant)
                            }
                        }

                        Text("Short reading passages with tap-to-translate words, audio, and quick comprehension checks will appear here.")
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
        .accessibilityIdentifier("root.read")
    }

    private var header: some View {
        HStack(spacing: AppSpacing.sm) {
            Text("Read")
                .font(AppTypography.displayLgMobile)
                .foregroundStyle(AppColors.onSurface)

            Chip(text: settings.level.code, style: .level)

            Spacer()

            IconButton(
                systemImage: "gearshape",
                accessibilityLabel: "Settings",
                action: openSettings
            )
            .accessibilityIdentifier("read.settingsButton")
        }
    }
}

#Preview("Light") {
    ReadRootView()
        .environment(AppSettings())
        .frame(width: 393, height: 760)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ReadRootView()
        .environment(AppSettings())
        .frame(width: 393, height: 760)
        .preferredColorScheme(.dark)
}
