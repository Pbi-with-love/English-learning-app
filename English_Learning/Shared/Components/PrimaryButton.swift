import SwiftUI

/// Full-width primary call-to-action button following the NordicLingo design tokens.
struct PrimaryButton: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    private enum Metrics {
        static let minHeight: CGFloat = 48
        static let disabledOpacity: Double = 0.45
    }

    init(
        title: String,
        systemImage: String? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.sm) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(AppTypography.labelLg)
                        .accessibilityHidden(true)
                }

                Text(title)
                    .font(AppTypography.labelLg)
                    .lineLimit(1)
            }
            .foregroundStyle(AppColors.onPrimary)
            .padding(.horizontal, AppSpacing.xl)
            .padding(.vertical, AppSpacing.md)
            .frame(maxWidth: .infinity, minHeight: Metrics.minHeight)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(AppColors.primary)
            )
            .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
        }
        .buttonStyle(TactileButtonStyle())
        .opacity(isEnabled ? 1 : Metrics.disabledOpacity)
    }
}

#Preview("Light") {
    VStack(spacing: AppSpacing.lg) {
        PrimaryButton(title: "Start lesson", systemImage: "play.fill") {}
        PrimaryButton(title: "Continue") {}
            .disabled(true)
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    VStack(spacing: AppSpacing.lg) {
        PrimaryButton(title: "Start lesson", systemImage: "play.fill") {}
        PrimaryButton(title: "Continue") {}
            .disabled(true)
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
