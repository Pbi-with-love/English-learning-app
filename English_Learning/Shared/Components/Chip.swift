import SwiftUI

/// Visual style variants for `Chip`.
enum ChipStyle: Hashable, Sendable {
    case level
    case neutral
    case success
    case warning
}

/// Pill-shaped status, tag, or CEFR level badge.
struct Chip: View {
    let text: String
    let style: ChipStyle

    init(text: String, style: ChipStyle = .neutral) {
        self.text = text
        self.style = style
    }

    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(foregroundColor)
            .lineLimit(1)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.xs)
            .background(
                Capsule()
                    .fill(backgroundColor)
            )
    }

    private var font: Font {
        switch style {
        case .level:
            AppTypography.monoSm
        case .neutral, .success, .warning:
            AppTypography.labelSm
        }
    }

    private var backgroundColor: Color {
        switch style {
        case .level:
            AppColors.primaryContainer
        case .neutral:
            AppColors.surfaceContainer
        case .success:
            AppColors.successContainer
        case .warning:
            AppColors.secondaryContainer
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .level:
            AppColors.onPrimaryContainer
        case .neutral:
            AppColors.onSurfaceVariant
        case .success:
            AppColors.onSuccessContainer
        case .warning:
            AppColors.onSecondaryContainer
        }
    }
}

#Preview("Light") {
    HStack(spacing: AppSpacing.sm) {
        Chip(text: "A2", style: .level)
        Chip(text: "EN ↔ FI", style: .neutral)
        Chip(text: "Mastered", style: .success)
        Chip(text: "12 due", style: .warning)
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    HStack(spacing: AppSpacing.sm) {
        Chip(text: "A2", style: .level)
        Chip(text: "EN ↔ FI", style: .neutral)
        Chip(text: "Mastered", style: .success)
        Chip(text: "12 due", style: .warning)
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
