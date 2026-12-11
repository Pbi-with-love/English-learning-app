import SwiftUI

/// Circular 44×44pt icon-only button meeting Apple HIG touch-target sizing.
struct IconButton: View {
    let systemImage: String
    let accessibilityLabel: String
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    private enum Metrics {
        static let hitTarget: CGFloat = 44
        static let borderWidth: CGFloat = 1
        static let disabledOpacity: Double = 0.45
    }

    init(
        systemImage: String,
        accessibilityLabel: String,
        action: @escaping () -> Void
    ) {
        self.systemImage = systemImage
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(AppTypography.titleMd)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .frame(width: Metrics.hitTarget, height: Metrics.hitTarget)
                .background(
                    Circle()
                        .fill(AppColors.surfaceContainerLowest)
                )
                .overlay(
                    Circle()
                        .stroke(AppColors.outlineVariant.opacity(0.7), lineWidth: Metrics.borderWidth)
                )
                .contentShape(Circle())
                .accessibilityHidden(true)
        }
        .buttonStyle(TactileButtonStyle())
        .accessibilityLabel(accessibilityLabel)
        .opacity(isEnabled ? 1 : Metrics.disabledOpacity)
    }
}

#Preview("Light") {
    HStack(spacing: AppSpacing.sm) {
        IconButton(systemImage: "plus", accessibilityLabel: "Create new deck") {}
        IconButton(systemImage: "gearshape", accessibilityLabel: "Settings") {}
        IconButton(systemImage: "xmark", accessibilityLabel: "Close") {}
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    HStack(spacing: AppSpacing.sm) {
        IconButton(systemImage: "plus", accessibilityLabel: "Create new deck") {}
        IconButton(systemImage: "gearshape", accessibilityLabel: "Settings") {}
        IconButton(systemImage: "xmark", accessibilityLabel: "Close") {}
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
