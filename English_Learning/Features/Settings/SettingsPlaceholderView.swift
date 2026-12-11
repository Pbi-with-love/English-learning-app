import SwiftUI

/// Placeholder settings sheet showing current language pair and CEFR level; replaced in Spec 002.
struct SettingsPlaceholderView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    private enum Metrics {
        static let sheetWidth: CGFloat = 393
        static let sheetMinHeight: CGFloat = 360
    }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.lg) {
            HStack(spacing: AppSpacing.sm) {
                Text("Settings")
                    .font(AppTypography.headlineLg)
                    .foregroundStyle(AppColors.onSurface)

                Spacer()

                IconButton(systemImage: "xmark", accessibilityLabel: "Close") {
                    dismiss()
                }
                .accessibilityIdentifier("settings.closeButton")
            }

            CardContainer {
                VStack(alignment: .leading, spacing: AppSpacing.md) {
                    HStack {
                        Text("Language pair")
                            .font(AppTypography.bodyMd)
                            .foregroundStyle(AppColors.onSurfaceVariant)

                        Spacer()

                        Text("\(settings.pair.sourceLabel) → \(settings.pair.targetLabel)")
                            .font(AppTypography.titleMd)
                            .foregroundStyle(AppColors.onSurface)
                    }

                    Divider()
                        .overlay(AppColors.outlineVariant.opacity(0.5))

                    HStack {
                        Text("Current level")
                            .font(AppTypography.bodyMd)
                            .foregroundStyle(AppColors.onSurfaceVariant)

                        Spacer()

                        Chip(text: settings.level.code, style: .level)
                    }
                }
            }

            Text("Language pair, level, and appearance controls will be configurable here.")
                .font(AppTypography.bodySm)
                .foregroundStyle(AppColors.onSurfaceVariant)

            Spacer()

            PrimaryButton(title: "Done") {
                dismiss()
            }
            .accessibilityIdentifier("settings.doneButton")
        }
        .padding(AppSpacing.lg)
        .frame(width: Metrics.sheetWidth)
        .frame(minHeight: Metrics.sheetMinHeight)
        .background(AppColors.surface)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("settings.root")
    }
}

#Preview("Light") {
    SettingsPlaceholderView()
        .environment(AppSettings())
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    SettingsPlaceholderView()
        .environment(AppSettings())
        .preferredColorScheme(.dark)
}
