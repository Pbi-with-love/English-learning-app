import SwiftUI

/// Placeholder root view for the Cards (Flashcards + FSRS) tab; replaced in Spec 002.
struct CardsRootView: View {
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

                                Image(systemName: "rectangle.on.rectangle")
                                    .font(AppTypography.titleMd)
                                    .foregroundStyle(AppColors.primary)
                            }
                            .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                                Text("Spaced-repetition decks")
                                    .font(AppTypography.titleMd)
                                    .foregroundStyle(AppColors.onSurface)

                                Text("\(MockData.decks.count) starter decks · \(settings.pair.shortLabel)")
                                    .font(AppTypography.bodySm)
                                    .foregroundStyle(AppColors.onSurfaceVariant)
                            }
                        }

                        Text("Your custom decks, built-in starter sets, and daily FSRS review queue will live here.")
                            .font(AppTypography.bodyMd)
                            .foregroundStyle(AppColors.onSurfaceVariant)

                        HStack(spacing: AppSpacing.sm) {
                            Chip(text: "24 due", style: .warning)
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
        .accessibilityIdentifier("root.cards")
    }

    private var header: some View {
        HStack(spacing: AppSpacing.sm) {
            Text("Cards")
                .font(AppTypography.displayLgMobile)
                .foregroundStyle(AppColors.onSurface)

            Chip(text: settings.pair.shortLabel, style: .neutral)

            Spacer()

            IconButton(
                systemImage: "gearshape",
                accessibilityLabel: "Settings",
                action: openSettings
            )
            .accessibilityIdentifier("cards.settingsButton")
        }
    }
}

#Preview("Light") {
    CardsRootView()
        .environment(AppSettings())
        .frame(width: 393, height: 760)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    CardsRootView()
        .environment(AppSettings())
        .frame(width: 393, height: 760)
        .preferredColorScheme(.dark)
}
