import SwiftUI

/// Deck detail screen displaying deck summary, Review CTA, live search, and editable card list.
struct DeckDetailView: View {
    private let allDecks: [FlashcardDeck]
    private let onDeckChange: (FlashcardDeck) -> Void
    private let onMoveCard: (FlashcardItem, Bool, String) -> Void
    private let onReturnToDecks: () -> Void

    @State private var model: DeckDetailModel
    @State private var editorPresentation: EditorPresentation?
    @State private var isReviewPresented = false

    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private enum EditorPresentation: Identifiable {
        case create
        case edit(FlashcardItem)

        var id: String {
            switch self {
            case .create:
                "create"
            case .edit(let card):
                "edit-\(card.id)"
            }
        }

        var editingCard: FlashcardItem? {
            switch self {
            case .create:
                nil
            case .edit(let card):
                card
            }
        }
    }

    private enum Metrics {
        static let headerControlMinHeight: CGFloat = 44
        static let iconBadgeSize: CGFloat = 48
        static let searchMinHeight: CGFloat = 44
        static let rowMinHeight: CGFloat = 44
        static let borderWidth: CGFloat = 1
    }

    init(
        deck: FlashcardDeck,
        allDecks: [FlashcardDeck] = FlashcardsMock.decks,
        onDeckChange: @escaping (FlashcardDeck) -> Void = { _ in },
        onMoveCard: @escaping (FlashcardItem, Bool, String) -> Void = { _, _, _ in },
        onReturnToDecks: @escaping () -> Void = {}
    ) {
        self.allDecks = allDecks
        self.onDeckChange = onDeckChange
        self.onMoveCard = onMoveCard
        self.onReturnToDecks = onReturnToDecks
        _model = State(initialValue: DeckDetailModel(deck: deck))
    }

    var body: some View {
        VStack(spacing: 0) {
            contextualHeader
            Divider()
                .overlay(AppColors.outlineVariant.opacity(0.6))

            ScrollView {
                VStack(alignment: .leading, spacing: AppSpacing.lg) {
                    deckHeaderSection
                    searchField
                    cardsContentSection
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.lg)
                .padding(.bottom, AppSpacing.xxl)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppColors.surface)
        .navigationBarBackButtonHidden(true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("deckDetail.root")
        .onChange(of: model.deck) { _, updatedDeck in
            onDeckChange(updatedDeck)
        }
        .sheet(item: $editorPresentation) { presentation in
            editorSheet(for: presentation)
        }
        .navigationDestination(isPresented: $isReviewPresented) {
            ReviewSessionView(
                deckName: model.deck.name,
                cards: model.deck.cards,
                onDone: {
                    isReviewPresented = false
                    onReturnToDecks()
                }
            )
        }
        .animation(AppMotion.sheetEnter(reduceMotion: reduceMotion), value: editorPresentation?.id)
    }

    private var contextualHeader: some View {
        HStack(spacing: AppSpacing.sm) {
            Button {
                dismiss()
            } label: {
                HStack(spacing: AppSpacing.xs) {
                    Image(systemName: "chevron.left")
                        .font(AppTypography.labelLg)
                        .accessibilityHidden(true)

                    Text("Cards")
                        .font(AppTypography.labelLg)
                }
                .foregroundStyle(AppColors.primary)
                .frame(minHeight: Metrics.headerControlMinHeight)
                .contentShape(Rectangle())
            }
            .buttonStyle(TactileButtonStyle())
            .accessibilityLabel("Back to Cards")
            .accessibilityIdentifier("deckDetail.backButton")

            Spacer()

            IconButton(
                systemImage: "plus",
                accessibilityLabel: "Add card to deck"
            ) {
                editorPresentation = .create
            }
            .accessibilityIdentifier("deckDetail.addCardButton")
        }
        .padding(.horizontal, AppSpacing.lg)
        .padding(.vertical, AppSpacing.sm)
        .background(colorScheme == .dark ? AppColors.surface : AppColors.surfaceContainerLow)
    }

    private var deckHeaderSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(spacing: AppSpacing.md) {
                deckIconBadge

                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(model.deck.name)
                        .font(AppTypography.headlineLg)
                        .foregroundStyle(AppColors.onSurface)

                    Text("\(model.deck.displayCardCount) cards · \(model.deck.pair.shortLabel)")
                        .font(AppTypography.bodySm)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .monospacedDigit()
                }
            }

            PrimaryButton(title: "Review (\(model.deck.dueCount) due)") {
                isReviewPresented = true
            }
            .disabled(model.deck.cards.isEmpty)
            .accessibilityIdentifier("deckDetail.reviewButton")
        }
    }

    private var deckIconBadge: some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppRadius.md)
                .fill(badgeBackground)
                .frame(width: Metrics.iconBadgeSize, height: Metrics.iconBadgeSize)

            Image(systemName: model.deck.systemImage)
                .font(AppTypography.headlineMd)
                .foregroundStyle(badgeForeground)
        }
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .stroke(AppColors.outlineVariant.opacity(0.5), lineWidth: Metrics.borderWidth)
        )
        .accessibilityHidden(true)
    }

    private var searchField: some View {
        HStack(spacing: AppSpacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSurfaceVariant)
                .accessibilityHidden(true)

            TextField("Search cards...", text: $model.searchQuery)
                .font(AppTypography.bodyMd)
                .foregroundStyle(AppColors.onSurface)
                .textFieldStyle(.plain)
                .accessibilityLabel("Search cards in deck")
                .accessibilityIdentifier("deckDetail.searchField")

            if !model.searchQuery.isEmpty {
                Button {
                    model.searchQuery = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(AppTypography.bodyMd)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .frame(width: Metrics.searchMinHeight, height: Metrics.searchMinHeight)
                        .contentShape(Rectangle())
                        .accessibilityHidden(true)
                }
                .buttonStyle(TactileButtonStyle())
                .accessibilityLabel("Clear search")
                .accessibilityIdentifier("deckDetail.clearSearchButton")
            }
        }
        .padding(.leading, AppSpacing.md)
        .padding(.trailing, model.searchQuery.isEmpty ? AppSpacing.md : 0)
        .frame(minHeight: Metrics.searchMinHeight)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .fill(AppColors.surfaceContainerLowest)
        )
        .overlay(
            RoundedRectangle(cornerRadius: AppRadius.md)
                .stroke(AppColors.outlineVariant.opacity(0.8), lineWidth: Metrics.borderWidth)
        )
    }

    @ViewBuilder
    private var cardsContentSection: some View {
        if model.hasNoSearchMatches {
            noMatchesView
        } else if model.deck.cards.isEmpty {
            emptyDeckView
        } else {
            CardContainer(padding: 0) {
                VStack(spacing: 0) {
                    let cards = model.filteredCards
                    ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                        cardRow(card)
                        if index < cards.count - 1 {
                            Divider()
                                .overlay(AppColors.outlineVariant.opacity(0.4))
                        }
                    }
                }
            }
        }
    }

    private func cardRow(_ card: FlashcardItem) -> some View {
        Button {
            editorPresentation = .edit(card)
        } label: {
            HStack(alignment: .center, spacing: AppSpacing.md) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(card.front)
                        .font(AppTypography.targetLg)
                        .foregroundStyle(AppColors.onSurface)
                        .multilineTextAlignment(.leading)

                    Text(card.back)
                        .font(AppTypography.bodySm)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: AppSpacing.sm)

                VStack(alignment: .trailing, spacing: AppSpacing.xs) {
                    Chip(text: card.statusTitle, style: chipStyle(for: card.statusKind))

                    Text(card.statusDetail)
                        .font(AppTypography.bodySm)
                        .foregroundStyle(AppColors.onSurfaceVariant)
                }
            }
            .padding(AppSpacing.lg)
            .frame(maxWidth: .infinity, minHeight: Metrics.rowMinHeight, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(TactileButtonStyle())
        .accessibilityIdentifier("deckDetail.cardRow.\(card.id)")
    }

    private var noMatchesView: some View {
        CardContainer {
            VStack(spacing: AppSpacing.md) {
                Image(systemName: "magnifyingglass")
                    .font(AppTypography.headlineLg)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .accessibilityHidden(true)

                Text("No cards match")
                    .font(AppTypography.titleMd)
                    .foregroundStyle(AppColors.onSurface)

                Text("Try searching with another word in \(model.deck.pair.targetLabel) or \(model.deck.pair.sourceLabel).")
                    .font(AppTypography.bodySm)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .multilineTextAlignment(.center)

                SecondaryButton(title: "Clear search") {
                    model.searchQuery = ""
                }
                .accessibilityIdentifier("deckDetail.resetSearchButton")
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppSpacing.md)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("deckDetail.noMatches")
    }

    private var emptyDeckView: some View {
        CardContainer {
            VStack(spacing: AppSpacing.md) {
                Image(systemName: "rectangle.stack.badge.plus")
                    .font(AppTypography.headlineLg)
                    .foregroundStyle(AppColors.primary)
                    .accessibilityHidden(true)

                Text("No cards in this deck yet")
                    .font(AppTypography.titleMd)
                    .foregroundStyle(AppColors.onSurface)

                Text("Add your first card to begin practicing.")
                    .font(AppTypography.bodySm)
                    .foregroundStyle(AppColors.onSurfaceVariant)
                    .multilineTextAlignment(.center)

                PrimaryButton(title: "Add card", systemImage: "plus") {
                    editorPresentation = .create
                }
                .accessibilityIdentifier("deckDetail.emptyAddCardButton")
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppSpacing.md)
        }
    }

    private func editorSheet(for presentation: EditorPresentation) -> some View {
        let decksForPicker = allDecks.contains(where: { $0.id == model.deck.id })
            ? allDecks
            : [model.deck] + allDecks

        return CardEditorSheet(
            pair: model.deck.pair,
            decks: decksForPicker,
            selectedDeckId: model.deck.id,
            editingCard: presentation.editingCard,
            onSave: { card, createReverse, targetDeckId in
                if targetDeckId == model.deck.id {
                    model.saveCard(card, createReverse: createReverse)
                } else {
                    if let existing = presentation.editingCard {
                        model.deleteCard(id: existing.id)
                    }
                    onMoveCard(card, createReverse, targetDeckId)
                }
            },
            onResetProgress: {
                if let existing = presentation.editingCard {
                    model.resetCardProgress(id: existing.id)
                }
            },
            onDelete: {
                if let existing = presentation.editingCard {
                    model.deleteCard(id: existing.id)
                }
            }
        )
    }

    private func chipStyle(for kind: FlashcardStatusKind) -> ChipStyle {
        switch kind {
        case .new: .level
        case .learning: .warning
        case .review: .success
        }
    }

    private var badgeBackground: LinearGradient {
        switch model.deck.accent {
        case .blue:
            LinearGradient(
                colors: [
                    AppColors.primaryContainer,
                    colorScheme == .dark ? AppColors.surfaceContainerHigh : AppColors.tealTint
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .teal:
            LinearGradient(
                colors: [
                    colorScheme == .dark ? AppColors.nordicTeal.opacity(0.35) : AppColors.tealTint,
                    AppColors.primaryContainer
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .terracotta:
            LinearGradient(
                colors: [AppColors.secondaryContainer, AppColors.tertiaryContainer],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    private var badgeForeground: Color {
        switch model.deck.accent {
        case .blue:
            AppColors.onPrimaryContainer
        case .teal:
            colorScheme == .dark ? AppColors.tealTint : AppColors.nordicTeal
        case .terracotta:
            AppColors.onTertiaryContainer
        }
    }
}

#Preview("Light") {
    NavigationStack {
        DeckDetailView(deck: FlashcardsMock.storeDeck)
    }
    .frame(width: 393, height: 760)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    NavigationStack {
        DeckDetailView(deck: FlashcardsMock.storeDeck)
    }
    .frame(width: 393, height: 760)
    .preferredColorScheme(.dark)
}
