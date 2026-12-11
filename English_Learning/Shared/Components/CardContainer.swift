import SwiftUI

/// Elevated Nordic card container with surfaceContainerLowest fill, 16pt corners, subtle border, and ambient shadow.
struct CardContainer<Content: View>: View {
    private let padding: CGFloat
    private let content: Content

    init(
        padding: CGFloat = AppSpacing.lg,
        @ViewBuilder content: () -> Content
    ) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .fill(AppColors.surfaceContainerLowest)
                    .cardShadow()
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.lg)
                    .stroke(AppColors.outlineVariant.opacity(0.6), lineWidth: 1)
            )
    }
}

#Preview("Light") {
    CardContainer {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("kauramaito")
                .font(AppTypography.targetLg)
                .foregroundStyle(AppColors.onSurface)
            Text("oat milk")
                .font(AppTypography.bodySm)
                .foregroundStyle(AppColors.onSurfaceVariant)
        }
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    CardContainer {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            Text("kauramaito")
                .font(AppTypography.targetLg)
                .foregroundStyle(AppColors.onSurface)
            Text("oat milk")
                .font(AppTypography.bodySm)
                .foregroundStyle(AppColors.onSurfaceVariant)
        }
    }
    .padding(AppSpacing.lg)
    .background(AppColors.surface)
    .preferredColorScheme(.dark)
}
