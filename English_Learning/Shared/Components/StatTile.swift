import SwiftUI

/// Compact metric tile displaying a monospaced figure above a descriptive label.
struct StatTile: View {
    let value: String
    let label: String

    private enum Metrics {
        static let borderWidth: CGFloat = 1
    }

    init(value: String, label: String) {
        self.value = value
        self.label = label
    }

    var body: some View {
        VStack(spacing: AppSpacing.xs) {
            Text(value)
                .font(AppTypography.headlineMd)
                .monospacedDigit()
                .foregroundStyle(AppColors.onSurface)
                .lineLimit(1)

            Text(label)
                .font(AppTypography.bodySm)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .lineLimit(1)
        }
        .multilineTextAlignment(.center)
        .padding(.vertical, AppSpacing.lg)
        .padding(.horizontal, AppSpacing.md)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.surfaceContainerLowest)
                .cardShadow()
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .stroke(AppColors.outlineVariant.opacity(0.6), lineWidth: Metrics.borderWidth)
        )
        .accessibilityElement(children: .combine)
    }
}

#Preview("Light") {
    HStack(spacing: AppSpacing.md) {
        StatTile(value: "24", label: "Due today")
        StatTile(value: "5 days", label: "Streak")
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    HStack(spacing: AppSpacing.md) {
        StatTile(value: "24", label: "Due today")
        StatTile(value: "5 days", label: "Streak")
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
