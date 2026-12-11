import SwiftUI

/// Full-screen flashcard review session with reveal state, 4-level rating controls, and close confirmation.
struct ReviewSessionView: View {
    private let onDone: () -> Void

    @State private var model: ReviewSessionModel
    @State private var showCloseConfirmation = false
    @State private var isCardPressed = false

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum Metrics {
        static let cardMinHeight: CGFloat = 400
        static let speakerButtonSize: CGFloat = 44
        static let ratingButtonMinHeight: CGFloat = 56
        static let borderWidth: CGFloat = 1
        static let cardPressedScale: CGFloat = 0.99
    }

    init(
        deckName: String,
        cards: [FlashcardItem],
        onDone: @escaping () -> Void
    ) {
        self.onDone = onDone
        _model = State(initialValue: ReviewSessionModel(deckName: deckName, cards: cards))
    }

    init(model: ReviewSessionModel, onDone: @escaping () -> Void) {
        self.onDone = onDone
        _model = State(initialValue: model)
    }

    var body: some View {
        Group {
            if model.isComplete {
                ReviewSummaryView(model: model, onDone: onDone)
            } else {
                sessionView
            }
        }
        .hidesTabBar()
        .navigationBarBackButtonHidden(true)
    }

    private var sessionView: some View {
        VStack(spacing: 0) {
            ProgressHeader(
                onClose: handleClose,
                current: model.progressCurrent,
                total: model.progressTotal
            )
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)

            Spacer(minLength: AppSpacing.sm)

            if let card = model.currentCard {
                flashcardView(for: card)
                    .padding(.horizontal, AppSpacing.lg)
            }

            Spacer(minLength: AppSpacing.sm)

            bottomActions
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.sm)
                .padding(.bottom, AppSpacing.xl)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(backgroundCanvas)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("review.root")
        .alert("Leave review session?", isPresented: $showCloseConfirmation) {
            Button("End session", role: .destructive) {
                dismiss()
            }
            Button("Keep reviewing", role: .cancel) {}
        } message: {
            Text("Your progress from this session won't be saved.")
        }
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

    private func flashcardView(for card: FlashcardItem) -> some View {
        cardContent(for: card)
            .frame(maxWidth: .infinity, minHeight: Metrics.cardMinHeight)
            .allowsHitTesting(false)
            .background {
                Button {
                    revealCard()
                } label: {
                    RoundedRectangle(cornerRadius: AppRadius.xl)
                        .fill(AppColors.surfaceContainerLowest)
                        .overlay(
                            RoundedRectangle(cornerRadius: AppRadius.xl)
                                .stroke(AppColors.outlineVariant.opacity(0.7), lineWidth: Metrics.borderWidth)
                        )
                        .cardShadow()
                }
                .buttonStyle(FlashcardTapStyle(isEnabled: !model.isRevealed, isPressed: $isCardPressed))
                .accessibilityLabel(model.isRevealed ? "Flashcard" : "Flashcard, tap to reveal answer")
                .accessibilityIdentifier("review.flashcard")
            }
            .overlay(alignment: .topTrailing) {
                speakerButton
                    .padding(.top, AppSpacing.xl)
                    .padding(.trailing, AppSpacing.xl)
            }
            .scaleEffect(isCardPressed && !model.isRevealed && !reduceMotion ? Metrics.cardPressedScale : 1)
            .animation(AppMotion.tapFeedback(reduceMotion: reduceMotion), value: isCardPressed)
    }

    private func cardContent(for card: FlashcardItem) -> some View {
        VStack(spacing: AppSpacing.lg) {
            HStack {
                deckNamePill
                Spacer()
                Color.clear
                    .frame(width: Metrics.speakerButtonSize, height: Metrics.speakerButtonSize)
            }

            Spacer(minLength: AppSpacing.sm)

            if model.isRevealed {
                cardBackContent(for: card)
            } else {
                cardFrontContent(for: card)
            }

            Spacer(minLength: AppSpacing.sm)

            Text(model.isRevealed ? "Rate how well you remembered" : "Tap card to reveal answer")
                .font(AppTypography.bodySm)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .multilineTextAlignment(.center)
        }
        .padding(AppSpacing.xl)
    }

    private var deckNamePill: some View {
        Text(model.deckName)
            .font(AppTypography.labelSm)
            .foregroundStyle(colorScheme == .dark ? AppColors.onPrimaryContainer : AppColors.nordicTeal)
            .lineLimit(1)
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.xs)
            .background(
                Capsule()
                    .fill(colorScheme == .dark ? AppColors.primaryContainer : AppColors.tealTint)
            )
    }

    private var speakerButton: some View {
        Button {
            // Audio playback is wired in a later phase.
        } label: {
            Image(systemName: "speaker.wave.2")
                .font(AppTypography.titleMd)
                .foregroundStyle(AppColors.onPrimaryContainer)
                .frame(width: Metrics.speakerButtonSize, height: Metrics.speakerButtonSize)
                .background(
                    Circle()
                        .fill(AppColors.primaryContainer)
                )
                .contentShape(Circle())
                .accessibilityHidden(true)
        }
        .buttonStyle(TactileButtonStyle())
        .accessibilityLabel("Play pronunciation")
        .accessibilityIdentifier("review.speakerButton")
    }

    private func cardFrontContent(for card: FlashcardItem) -> some View {
        VStack(spacing: AppSpacing.sm) {
            Text(card.front)
                .font(AppTypography.displayLg)
                .foregroundStyle(AppColors.onSurface)
                .multilineTextAlignment(.center)

            if let lemma = card.lemma, !lemma.isEmpty {
                Text(lemma)
                    .font(AppTypography.bodyMd)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .multilineTextAlignment(.center)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("review.cardFront")
    }

    private func cardBackContent(for card: FlashcardItem) -> some View {
        VStack(spacing: AppSpacing.lg) {
            Text(card.front)
                .font(AppTypography.titleMd)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .multilineTextAlignment(.center)

            VStack(spacing: AppSpacing.xs) {
                Text("Meaning")
                    .font(AppTypography.labelMd)
                    .foregroundStyle(colorScheme == .dark ? AppColors.primary : AppColors.nordicTeal)

                Text(card.back)
                    .font(AppTypography.displayLgMobile)
                    .foregroundStyle(AppColors.onSurface)
                    .multilineTextAlignment(.center)
            }

            if hasExample(for: card) {
                exampleBox(for: card)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("review.cardBack")
    }

    private func hasExample(for card: FlashcardItem) -> Bool {
        let hasText = !(card.example?.isEmpty ?? true)
        let hasTranslation = !(card.exampleTranslation?.isEmpty ?? true)
        return hasText || hasTranslation
    }

    private func exampleBox(for card: FlashcardItem) -> some View {
        VStack(spacing: AppSpacing.xs) {
            if let example = card.example, !example.isEmpty {
                Text(example)
                    .font(AppTypography.targetLg)
                    .foregroundStyle(AppColors.onSurface)
                    .multilineTextAlignment(.center)
            }

            if let translation = card.exampleTranslation, !translation.isEmpty {
                Text(translation)
                    .font(AppTypography.bodySm)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .fill(AppColors.surfaceContainerLow)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.lg)
                .stroke(AppColors.outlineVariant.opacity(0.5), lineWidth: Metrics.borderWidth)
        )
    }

    @ViewBuilder
    private var bottomActions: some View {
        if model.isRevealed {
            HStack(spacing: AppSpacing.sm) {
                ForEach(ReviewRating.allCases, id: \.self) { rating in
                    ratingButton(for: rating)
                }
            }
        } else {
            PrimaryButton(title: "Show answer") {
                revealCard()
            }
            .accessibilityIdentifier("review.showAnswerButton")
        }
    }

    private func ratingButton(for rating: ReviewRating) -> some View {
        let palette = ratingPalette(for: rating)

        return Button {
            rateCard(rating)
        } label: {
            VStack(spacing: AppSpacing.xs) {
                Text(rating.title)
                    .font(AppTypography.labelMd)
                    .lineLimit(1)

                Text(rating.mockInterval)
                    .font(AppTypography.monoSm)
                    .lineLimit(1)
            }
            .foregroundStyle(palette.foreground)
            .padding(.vertical, AppSpacing.md)
            .padding(.horizontal, AppSpacing.xs)
            .frame(maxWidth: .infinity, minHeight: Metrics.ratingButtonMinHeight)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .fill(palette.background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.md)
                    .stroke(palette.border, lineWidth: Metrics.borderWidth)
            )
            .contentShape(RoundedRectangle(cornerRadius: AppRadius.md))
        }
        .buttonStyle(TactileButtonStyle())
        .accessibilityLabel("\(rating.title), \(rating.mockInterval)")
        .accessibilityIdentifier("review.rate.\(rating.rawValue)")
    }

    private func ratingPalette(for rating: ReviewRating) -> (background: Color, foreground: Color, border: Color) {
        switch rating {
        case .again:
            (AppColors.errorContainer, AppColors.onErrorContainer, AppColors.error.opacity(0.4))
        case .hard:
            (AppColors.tertiaryContainer, AppColors.onTertiaryContainer, AppColors.tertiary.opacity(0.4))
        case .good:
            (AppColors.successContainer, AppColors.onSuccessContainer, AppColors.success.opacity(0.4))
        case .easy:
            (AppColors.primaryContainer, AppColors.onPrimaryContainer, AppColors.primary.opacity(0.4))
        }
    }

    private func handleClose() {
        if model.needsCloseConfirmation {
            showCloseConfirmation = true
        } else {
            dismiss()
        }
    }

    private func revealCard() {
        guard !model.isRevealed else { return }
        withAnimation(AppMotion.tapFeedback(reduceMotion: reduceMotion)) {
            model.reveal()
        }
    }

    private func rateCard(_ rating: ReviewRating) {
        withAnimation(AppMotion.tapFeedback(reduceMotion: reduceMotion)) {
            model.rate(rating)
        }
    }
}

/// Propagates press state for the flashcard surface only while the card is unrevealed.
private struct FlashcardTapStyle: ButtonStyle {
    let isEnabled: Bool
    @Binding var isPressed: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, pressed in
                isPressed = isEnabled && pressed
            }
    }
}

#Preview("Light - Front") {
    ReviewSessionView(
        deckName: FlashcardsMock.storeDeck.name,
        cards: FlashcardsMock.storeCards,
        onDone: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.light)
}

#Preview("Dark - Front") {
    ReviewSessionView(
        deckName: FlashcardsMock.storeDeck.name,
        cards: FlashcardsMock.storeCards,
        onDone: {}
    )
    .frame(width: 393, height: 852)
    .preferredColorScheme(.dark)
}

#Preview("Light - Revealed") {
    let model = ReviewSessionModel(
        deckName: FlashcardsMock.storeDeck.name,
        cards: FlashcardsMock.storeCards
    )
    model.reveal()

    return ReviewSessionView(model: model, onDone: {})
        .frame(width: 393, height: 852)
        .preferredColorScheme(.light)
}

#Preview("Dark - Revealed") {
    let model = ReviewSessionModel(
        deckName: FlashcardsMock.storeDeck.name,
        cards: FlashcardsMock.storeCards
    )
    model.reveal()

    return ReviewSessionView(model: model, onDone: {})
        .frame(width: 393, height: 852)
        .preferredColorScheme(.dark)
}
