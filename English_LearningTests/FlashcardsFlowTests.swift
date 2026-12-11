import Testing
@testable import English_Learning

@MainActor
struct FlashcardsFlowTests {

    @Test func reviewFlowEndToEndFromDeckListToSummary() {
        let deckList = DeckListModel(decks: FlashcardsMock.decks)
        guard let storeDeck = deckList.deck(withId: FlashcardsMock.storeDeck.id) else {
            Issue.record("Expected 'At the store' deck in DeckListModel")
            return
        }

        let review = ReviewSessionModel(deckName: storeDeck.name, cards: storeDeck.cards)
        #expect(review.isComplete == false)
        #expect(review.progressTotal == storeDeck.cards.count)

        var rated = 0
        while !review.isComplete {
            #expect(review.isRevealed == false)
            review.reveal()
            #expect(review.isRevealed == true)
            review.rate(.good)
            rated += 1
        }

        #expect(rated == storeDeck.cards.count)
        #expect(review.reviewedCount == storeDeck.cards.count)
        #expect(review.count(for: .good) == storeDeck.cards.count)
        #expect(review.count(for: .again) == 0)
        #expect(review.count(for: .hard) == 0)
        #expect(review.count(for: .easy) == 0)
        #expect(review.accuracyPercent == 100)
        #expect(review.needsCloseConfirmation == false)
    }

    @Test func cardCreateSearchResetAndDeleteFlow() {
        let deckList = DeckListModel(decks: FlashcardsMock.decks)
        guard let storeDeck = deckList.deck(withId: FlashcardsMock.storeDeck.id) else {
            Issue.record("Expected 'At the store' deck")
            return
        }

        let detail = DeckDetailModel(deck: storeDeck)
        let initialCount = detail.deck.cards.count

        // Create a new card with reverse card enabled
        let editor = CardEditorModel(selectedDeckId: storeDeck.id)
        editor.front = "kahvi"
        editor.back = "coffee"
        editor.lemma = "kahvi"
        editor.example = "Yksi kahvi, kiitos."
        editor.createReverse = true
        #expect(editor.isValid == true)

        let newCard = editor.buildCard()
        detail.saveCard(newCard, createReverse: editor.createReverse)
        #expect(detail.deck.cards.count == initialCount + 2)

        // Search finds forward and reverse cards
        detail.searchQuery = "kahvi"
        #expect(detail.filteredCards.count == 2)
        detail.searchQuery = ""

        // Reset progress resets card status to .new / "due today"
        detail.resetCardProgress(id: "card-muovikassi")
        let resetCard = detail.deck.cards.first(where: { $0.id == "card-muovikassi" })
        #expect(resetCard?.statusKind == .new)
        #expect(resetCard?.statusDetail == "due today")

        // Delete the newly created forward card and sync back to DeckListModel
        detail.deleteCard(id: newCard.id)
        #expect(detail.deck.cards.count == initialCount + 1)

        deckList.updateDeck(detail.deck)
        #expect(deckList.deck(withId: storeDeck.id)?.cards.count == initialCount + 1)
    }

    @Test func emptyDeckListCreateAndAddRecommendedFlow() {
        let deckList = DeckListModel(decks: [], recommendedDecks: FlashcardsMock.recommendedDecks)
        #expect(deckList.isEmpty == true)
        #expect(deckList.totalDueCount == 0)
        #expect(deckList.allReviewCards().isEmpty == true)

        // Create a custom deck
        deckList.addDeck(name: "Travel Finnish", systemImage: "airplane", pair: MockData.defaultPair)
        #expect(deckList.isEmpty == false)
        #expect(deckList.decks.count == 1)
        #expect(deckList.decks[0].name == "Travel Finnish")

        // Add a recommended deck
        let recommended = FlashcardsMock.recommendedDecks[0]
        deckList.addRecommendedDeck(recommended, pair: MockData.defaultPair)
        #expect(deckList.decks.count == 2)
        #expect(deckList.addedRecommendedIDs.contains(recommended.id) == true)
        #expect(!deckList.allReviewCards().isEmpty)
    }
}
