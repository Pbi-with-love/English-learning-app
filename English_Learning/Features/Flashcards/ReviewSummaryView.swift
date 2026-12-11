import SwiftUI

/// End-of-session summary displaying review stats, ratings breakdown bars, forecast banner, and Done action.
struct ReviewSummaryView: View {
    let model: ReviewSessionModel
    let onDone: () -> Void

    @Environment(\.colorScheme) private var colorScheme

    private enum Metrics {
        static let badgeSize: CGFloat = 80
        static let badgeBorderWidth: CGFloat = 4
        static let barLabelWidth: CGFloat = 48
        static let barHeight: CGFloat = 12
        static let barCountWidth: CGFloat = 28
        static let borderWidth: CGFloat = 1
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: AppSpacing.xl) {
                    celebrationHeader
                    statsRow
                    ratingsBreakdownCard
                    forecastBanner
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.xxl)
                .padding(.bottom, AppSpacing.lg)
            }

            PrimaryButton(title: "Done", action: onDone)
                .accessibilityIdentifier("reviewSummary.doneButton")
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.sm)
                .padding(.bottom, AppSpacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(backgroundCanvas)
        .hidesTabBar()
        .navigationBarBackButtonHidden(true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("reviewSummary.root")
    }

    @ViewBuilder
    private var backgroundCanvas: some View {
        if colorScheme == .dark {
            AppColors.surface
        } else {
            LinearGradient(
                colors: [
                    AppColors.iceBlue,
                    AppColors.surface,
                    AppColors.tealTint.opacity(0.6)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var celebrationHeader: some View {
        VStack(spacing: AppSpacing.md) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: colorScheme == .dark
                                ? [AppColors.primaryContainer, AppColors.nordicTeal.opacity(0.85)]
                                : [AppColors.primary, AppColors.nordicTeal],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: Metrics.badgeSize, height: Metrics.badgeSize)
                    .overlay(
                        Circle()
                            .stroke(AppColors.surfaceContainerLowest, lineWidth: Metrics.badgeBorderWidth)
                    )
                    .cardShadow()

                Image(systemName: "checkmark.seal.fill")
                    .font(AppTypography.displayLg)
                    .foregroundStyle(colorScheme == .dark ? AppColors.onPrimaryContainer : AppColors.onPrimary)
            }
            .accessibilityHidden(true)

            VStack(spacing: AppSpacing.xs) {
                Text("Session complete")
                    .font(AppTypography.displayLgMobile)
                    .foregroundStyle(AppColors.onSurface)

                Text("Great consistency today")
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurfaceVariant)
            }
            .multilineTextAlignment(.center)
        }
    }

    private var statsRow: some View {
        HStack(spacing: AppSpacing.sm) {
            StatTile(value: "\(model.reviewedCount)", label: "Reviewed")
            StatTile(value: "\(model.accuracyPercent)%", label: "Accuracy")
            StatTile(value: model.formattedDuration, label: "Time")
        }
    }

    private var ratingsBreakdownCard: some View {
        CardContainer {
            VStack(alignment: .leading, spacing: AppSpacing.md) {
                Text("Ratings breakdown")
                    .font(AppTypography.titleMd)
                    .foregroundStyle(AppColors.onSurface)

                VStack(spacing: AppSpacing.sm) {
                    ForEach(ReviewRating.allCases, id: \.self) { rating in
                        ratingBarRow(for: rating)
                    }
                }
            }
        }
    }

    private func ratingBarRow(for rating: ReviewRating) -> some View {
        let count = model.count(for: rating)
        let ratio = CGFloat(count) / CGFloat(max(model.reviewedCount, 1))
        let colors = ratingBarColors(for: rating)

        return HStack(spacing: AppSpacing.sm) {
            Text(rating.title)
                .font(AppTypography.labelMd)
                .foregroundStyle(colors.label)
                .frame(width: Metrics.barLabelWidth, alignment: .leading)

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppColors.surfaceContainer)

                    Capsule()
                        .fill(colors.bar)
                        .frame(width: max(0, geometry.size.width * ratio))
                }
            }
            .frame(height: Metrics.barHeight)

            Text("\(count)")
                .font(AppTypography.monoSm)
                .monospacedDigit()
                .foregroundStyle(AppColors.onSurfaceVariant)
                .frame(width: Metrics.barCountWidth, alignment: .trailing)
        }
        .accessibilityElement(children: .combine)
    }

    private func ratingBarColors(for rating: ReviewRating) -> (label: Color, bar: Color) {
        switch rating {
        case .again:
            (AppColors.error, AppColors.errorRed)
        case .hard:
            (AppColors.tertiary, AppColors.warmAmber)
        case .good:
            (AppColors.success, AppColors.successGreen)
        case .easy:
            (AppColors.primary, AppColors.nordicSky)
        }
    }

    private var forecastBanner: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: "calendar.badge.clock")
                .font(AppTypography.titleMd)
                .foregroundStyle(AppColors.secondary)
                .accessibilityHidden(true)

            Text("Next review: tomorrow, \(model.tomorrowForecastCount) cards")
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSecondaryContainer)
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.secondaryContainer)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .stroke(AppColors.warmYellow.opacity(0.4), lineWidth: Metrics.borderWidth)
        )
    }
}

#Preview("Light") {
    let model = ReviewSessionModel(
        deckName: FlashcardsMock.storeDeck.name,
        cards: Array(FlashcardsMock.storeCards.prefix(4))
    )
    let sampleRatings: [ReviewRating] = [.again, .good, .good, .easy]
    for rating in sampleRatings {
        model.reveal()
        model.rate(rating)
    }

    return ReviewSummaryView(model: model, onDone: {})
        .frame(width: 393, height: 852)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    let model = ReviewSessionModel(
        deckName: FlashcardsMock.storeDeck.name,
        cards: Array(FlashcardsMock.storeCards.prefix(4))
    )
    let sampleRatings: [ReviewRating] = [.again, .hard, .good, .easy]
    for rating in sampleRatings {
        model.reveal()
        model.rate(rating)
    }

    return ReviewSummaryView(model: model, onDone: {})
        .frame(width: 393, height: 852)
        .preferredColorScheme(.dark)
}
