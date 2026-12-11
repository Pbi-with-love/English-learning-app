import SwiftUI

/// Full-screen session header with close button, capsule progress bar, and step counter.
struct ProgressHeader: View {
    let onClose: () -> Void
    let current: Int
    let total: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Metrics {
        static let barHeight: CGFloat = 8
    }

    init(
        onClose: @escaping () -> Void,
        current: Int,
        total: Int
    ) {
        self.onClose = onClose
        self.current = current
        self.total = total
    }

    private var clampedCurrent: Int {
        max(0, min(current, max(total, 0)))
    }

    private var progress: CGFloat {
        guard total > 0 else { return 0 }
        return CGFloat(clampedCurrent) / CGFloat(total)
    }

    var body: some View {
        HStack(spacing: AppSpacing.md) {
            IconButton(
                systemImage: "xmark",
                accessibilityLabel: "Close",
                action: onClose
            )
            .accessibilityIdentifier("progressHeader.close")

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppColors.surfaceContainerHigh)

                    Capsule()
                        .fill(AppColors.primary)
                        .frame(width: max(0, geometry.size.width * progress))
                }
            }
            .frame(height: Metrics.barHeight)
            .animation(AppMotion.tapFeedback(reduceMotion: reduceMotion), value: progress)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Progress")
            .accessibilityValue("\(clampedCurrent) of \(max(total, 0))")

            Text("\(clampedCurrent) / \(max(total, 0))")
                .font(AppTypography.monoSm)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .lineLimit(1)
        }
    }
}

#Preview("Light") {
    ProgressHeader(onClose: {}, current: 3, total: 8)
        .padding(AppSpacing.lg)
        .background(AppColors.surface)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ProgressHeader(onClose: {}, current: 3, total: 8)
        .padding(AppSpacing.lg)
        .background(AppColors.surface)
        .preferredColorScheme(.dark)
}
