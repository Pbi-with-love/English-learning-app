import Foundation
import Observation

/// View model managing the Cards tab deck list, queue summary, and recommended decks.
@MainActor
@Observable
final class DeckListModel {
    var decks: [FlashcardDeck]
    var recommendedDecks: [RecommendedDeck]
    var addedRecommendedIDs: Set<String> = []

    init(
        decks: [FlashcardDeck]? = nil,
        recommendedDecks: [RecommendedDeck] = FlashcardsMock.recommendedDecks,
        isEmptyByDefault: Bool = CommandLine.arguments.contains("-emptyDecks")
    ) {
        if let decks {
            self.decks = decks
        } else {
            self.decks = isEmptyByDefault ? [] : FlashcardsMock.decks
        }
        self.recommendedDecks = recommendedDecks
    }

    var isEmpty: Bool {
        decks.isEmpty
    }

    var totalDueCount: Int {
        decks.reduce(0) { $0 + $1.dueCount }
    }

    var newCount: Int {
        if hasDefaultDecksUnmodified {
            return 8
        }
        return countCards(ofKind: .new)
    }

    var learningCount: Int {
        if hasDefaultDecksUnmodified {
            return 6
        }
        return countCards(ofKind: .learning)
    }

    var reviewCount: Int {
        if hasDefaultDecksUnmodified {
            return 10
        }
        return countCards(ofKind: .review)
    }

    func addDeck(name: String, systemImage: String, pair: LanguagePair) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let accents = DeckAccent.allCases
        let accent = accents[decks.count % accents.count]
        let newDeck = FlashcardDeck(
            id: "deck-\(UUID().uuidString)",
            name: trimmed,
            pair: pair,
            systemImage: systemImage,
            accent: accent,
            cards: [],
            displayCardCount: 0,
            dueCount: 0
        )
        decks.append(newDeck)
    }

    func addRecommendedDeck(_ recommended: RecommendedDeck, pair: LanguagePair) {
        guard !addedRecommendedIDs.contains(recommended.id) else { return }
        addedRecommendedIDs.insert(recommended.id)

        guard !decks.contains(where: { $0.id == recommended.id }) else { return }
        let starterCards = FlashcardsMock.sampleCards(for: recommended)
        let newDeck = FlashcardDeck(
            id: recommended.id,
            name: recommended.name,
            pair: pair,
            systemImage: recommended.systemImage,
            accent: recommended.accent,
            cards: starterCards,
            displayCardCount: recommended.cardCount,
            dueCount: starterCards.count
        )
        decks.append(newDeck)
    }

    func deck(withId id: String) -> FlashcardDeck? {
        decks.first { $0.id == id }
    }

    func updateDeck(_ updated: FlashcardDeck) {
        guard let index = decks.firstIndex(where: { $0.id == updated.id }) else { return }
        decks[index] = updated
    }

    func allReviewCards() -> [FlashcardItem] {
        decks.flatMap(\.cards)
    }

    private var hasDefaultDecksUnmodified: Bool {
        decks == FlashcardsMock.decks
    }

    private func countCards(ofKind kind: FlashcardStatusKind) -> Int {
        decks.reduce(0) { total, deck in
            total + deck.cards.filter { $0.statusKind == kind }.count
        }
    }
}

/// View model managing a single deck's search filter and card CRUD operations.
@MainActor
@Observable
final class DeckDetailModel {
    var deck: FlashcardDeck
    var searchQuery: String = ""

    init(deck: FlashcardDeck) {
        self.deck = deck
    }

    var filteredCards: [FlashcardItem] {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return deck.cards }
        return deck.cards.filter { card in
            card.front.localizedCaseInsensitiveContains(trimmed)
                || card.back.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var hasNoSearchMatches: Bool {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && filteredCards.isEmpty
    }

    func saveCard(_ card: FlashcardItem, createReverse: Bool = false) {
        if let index = deck.cards.firstIndex(where: { $0.id == card.id }) {
            deck.cards[index] = card
        } else {
            deck.cards.append(card)
            deck.displayCardCount += 1
            deck.dueCount += 1
        }

        if createReverse {
            let reverseId = "\(card.id)-reverse"
            let reverseCard = FlashcardItem(
                id: reverseId,
                front: card.back,
                back: card.front,
                lemma: card.lemma,
                example: card.example,
                exampleTranslation: card.exampleTranslation,
                statusKind: .new,
                statusDetail: "due today"
            )
            if !deck.cards.contains(where: { $0.id == reverseId }) {
                deck.cards.append(reverseCard)
                deck.displayCardCount += 1
                deck.dueCount += 1
            }
        }
    }

    func deleteCard(id: String) {
        guard let index = deck.cards.firstIndex(where: { $0.id == id }) else { return }
        deck.cards.remove(at: index)
        deck.displayCardCount = max(0, deck.displayCardCount - 1)
        deck.dueCount = max(0, deck.dueCount - 1)
    }

    func resetCardProgress(id: String) {
        guard let index = deck.cards.firstIndex(where: { $0.id == id }) else { return }
        deck.cards[index].statusKind = .new
        deck.cards[index].statusDetail = "due today"
    }
}

/// View model managing creation and editing of a flashcard with inline validation.
@MainActor
@Observable
final class CardEditorModel {
    enum Mode: Equatable, Sendable {
        case create
        case edit(cardId: String)
    }

    let mode: Mode
    private let originalCard: FlashcardItem?

    var front: String
    var back: String
    var lemma: String
    var example: String
    var createReverse: Bool
    var selectedDeckId: String
    var frontTouched: Bool = false
    var backTouched: Bool = false

    init(selectedDeckId: String, createReverse: Bool = false) {
        self.mode = .create
        self.originalCard = nil
        self.front = ""
        self.back = ""
        self.lemma = ""
        self.example = ""
        self.createReverse = createReverse
        self.selectedDeckId = selectedDeckId
    }

    init(editing card: FlashcardItem, deckId: String, createReverse: Bool = false) {
        self.mode = .edit(cardId: card.id)
        self.originalCard = card
        self.front = card.front
        self.back = card.back
        self.lemma = card.lemma ?? ""
        self.example = card.example ?? ""
        self.createReverse = createReverse
        self.selectedDeckId = deckId
    }

    var isEditMode: Bool {
        if case .edit = mode {
            return true
        }
        return false
    }

    var navigationTitle: String {
        isEditMode ? "Edit card" : "New card"
    }

    var isValid: Bool {
        !trimmedFront.isEmpty && !trimmedBack.isEmpty
    }

    var frontError: String? {
        guard frontTouched, trimmedFront.isEmpty else { return nil }
        return "Front text is required."
    }

    var backError: String? {
        guard backTouched, trimmedBack.isEmpty else { return nil }
        return "Back text is required."
    }

    func touchFront() {
        frontTouched = true
    }

    func touchBack() {
        backTouched = true
    }

    func buildCard() -> FlashcardItem {
        let trimmedLemma = lemma.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedExample = example.trimmingCharacters(in: .whitespacesAndNewlines)
        let lemmaValue = trimmedLemma.isEmpty ? nil : trimmedLemma
        let exampleValue = trimmedExample.isEmpty ? nil : trimmedExample

        switch mode {
        case .create:
            return FlashcardItem(
                id: "card-\(UUID().uuidString)",
                front: trimmedFront,
                back: trimmedBack,
                lemma: lemmaValue,
                example: exampleValue,
                exampleTranslation: nil,
                statusKind: .new,
                statusDetail: "due today"
            )
        case .edit(let cardId):
            return FlashcardItem(
                id: cardId,
                front: trimmedFront,
                back: trimmedBack,
                lemma: lemmaValue,
                example: exampleValue,
                exampleTranslation: originalCard?.exampleTranslation,
                statusKind: originalCard?.statusKind ?? .new,
                statusDetail: originalCard?.statusDetail ?? "due today"
            )
        }
    }

    private var trimmedFront: String {
        front.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedBack: String {
        back.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// View model managing a flashcard review session and end-of-session summary metrics.
@MainActor
@Observable
final class ReviewSessionModel {
    let deckName: String
    let cards: [FlashcardItem]

    private(set) var currentIndex: Int = 0
    private(set) var isRevealed: Bool = false
    private(set) var isComplete: Bool = false
    private(set) var ratingCounts: [ReviewRating: Int] = [:]

    init(deckName: String, cards: [FlashcardItem]) {
        self.deckName = deckName
        self.cards = cards
        self.isComplete = cards.isEmpty
    }

    var currentCard: FlashcardItem? {
        guard !isComplete, cards.indices.contains(currentIndex) else { return nil }
        return cards[currentIndex]
    }

    var reviewedCount: Int {
        ratingCounts.values.reduce(0, +)
    }

    var progressCurrent: Int {
        guard !cards.isEmpty else { return 0 }
        return min(currentIndex + 1, cards.count)
    }

    var progressTotal: Int {
        cards.count
    }

    var needsCloseConfirmation: Bool {
        reviewedCount > 0 && !isComplete
    }

    var accuracyPercent: Int {
        guard reviewedCount > 0 else { return 0 }
        let passing = count(for: .good) + count(for: .easy)
        return Int((Double(passing) / Double(reviewedCount) * 100.0).rounded())
    }

    var formattedDuration: String {
        "1:45"
    }

    var tomorrowForecastCount: Int {
        15
    }

    func reveal() {
        guard !isComplete, currentCard != nil else { return }
        isRevealed = true
    }

    func rate(_ rating: ReviewRating) {
        guard !isComplete, isRevealed, currentCard != nil else { return }
        ratingCounts[rating, default: 0] += 1
        isRevealed = false

        if currentIndex + 1 < cards.count {
            currentIndex += 1
        } else {
            isComplete = true
        }
    }

    func count(for rating: ReviewRating) -> Int {
        ratingCounts[rating, default: 0]
    }
}
