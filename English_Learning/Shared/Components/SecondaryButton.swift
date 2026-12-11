import SwiftUI

/// Full-width secondary button matching the speak_processing Cancel action.
struct SecondaryButton: View {
    let title: String
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    private enum Metrics {
        static let minHeight: CGFloat = 48
        static let borderWidth: CGFloat = 1
        static let disabledOpacity: Double = 0.45
    }

    init(title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(AppTypography.labelLg)
                .lineLimit(1)
                .foregroundStyle(AppColors.primary)
                .padding(.horizontal, AppSpacing.xl)
                .padding(.vertical, AppSpacing.md)
                .frame(maxWidth: .infinity, minHeight: Metrics.minHeight)
                .background(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                        .fill(AppColors.surfaceContainerLowest)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md)
                        .stroke(AppColors.outlineVariant, lineWidth: Metrics.borderWidth)
                )
                .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
        }
        .buttonStyle(TactileButtonStyle())
        .opacity(isEnabled ? 1 : Metrics.disabledOpacity)
    }
}

#Preview("Light") {
    VStack(spacing: AppSpacing.lg) {
        SecondaryButton(title: "Cancel") {}
        SecondaryButton(title: "Skip") {}
            .disabled(true)
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    VStack(spacing: AppSpacing.lg) {
        SecondaryButton(title: "Cancel") {}
        SecondaryButton(title: "Skip") {}
            .disabled(true)
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
