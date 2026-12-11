import Testing
@testable import English_Learning

@MainActor
struct FlashcardsTests {

    @Test func deckSearchFiltersByFrontOrBack() {
        let deck = FlashcardsMock.storeDeck
        let model = DeckDetailModel(deck: deck)

        model.searchQuery = "kaura"
        #expect(model.filteredCards.count == 1)
        #expect(model.filteredCards.first?.front == "kauramaito")
        #expect(model.hasNoSearchMatches == false)

        model.searchQuery = "RECEIPT"
        #expect(model.filteredCards.count == 1)
        #expect(model.filteredCards.first?.front == "kuitti")
        #expect(model.hasNoSearchMatches == false)

        model.searchQuery = "   "
        #expect(model.filteredCards.count == deck.cards.count)
        #expect(model.hasNoSearchMatches == false)

        model.searchQuery = "nonexistent-word-xyz"
        #expect(model.filteredCards.isEmpty)
        #expect(model.hasNoSearchMatches == true)
    }

    @Test func cardEditorValidatesRequiredFields() {
        let createModel = CardEditorModel(selectedDeckId: FlashcardsMock.storeDeck.id)
        #expect(createModel.navigationTitle == "New card")
        #expect(createModel.isEditMode == false)
        #expect(createModel.isValid == false)
        #expect(createModel.frontError == nil)
        #expect(createModel.backError == nil)

        createModel.touchFront()
        createModel.touchBack()
        #expect(createModel.frontError != nil)
        #expect(createModel.backError != nil)

        createModel.front = "kahvi"
        #expect(createModel.frontError == nil)
        #expect(createModel.backError != nil)
        #expect(createModel.isValid == false)

        createModel.back = "coffee"
        #expect(createModel.backError == nil)
        #expect(createModel.isValid == true)

        createModel.front = "   "
        #expect(createModel.isValid == false)
        #expect(createModel.frontError != nil)

        let existing = FlashcardsMock.storeCards[0]
        let editModel = CardEditorModel(editing: existing, deckId: FlashcardsMock.storeDeck.id)
        #expect(editModel.navigationTitle == "Edit card")
        #expect(editModel.isEditMode == true)
        #expect(editModel.isValid == true)
    }

    @Test func reviewRevealRateAdvancesToNextCard() {
        let cards = Array(FlashcardsMock.storeCards.prefix(2))
        let model = ReviewSessionModel(deckName: "At the store", cards: cards)

        #expect(model.currentIndex == 0)
        #expect(model.currentCard?.id == cards[0].id)
        #expect(model.isRevealed == false)
        #expect(model.isComplete == false)
        #expect(model.needsCloseConfirmation == false)

        // Rating before reveal should not advance.
        model.rate(.good)
        #expect(model.currentIndex == 0)
        #expect(model.reviewedCount == 0)

        // Reveal then rate advances to next card and resets reveal state.
        model.reveal()
        #expect(model.isRevealed == true)

        model.rate(.good)
        #expect(model.currentIndex == 1)
        #expect(model.currentCard?.id == cards[1].id)
        #expect(model.isRevealed == false)
        #expect(model.reviewedCount == 1)
        #expect(model.needsCloseConfirmation == true)
        #expect(model.isComplete == false)

        // Finish last card -> summary state.
        model.reveal()
        model.rate(.easy)
        #expect(model.reviewedCount == 2)
        #expect(model.isComplete == true)
        #expect(model.needsCloseConfirmation == false)
    }

    @Test func reviewCountsAfterRatingFourCards() {
        let cards = Array(FlashcardsMock.storeCards.prefix(4))
        let model = ReviewSessionModel(deckName: "At the store", cards: cards)

        let ratings: [ReviewRating] = [.again, .hard, .good, .easy]
        for rating in ratings {
            model.reveal()
            model.rate(rating)
        }

        #expect(model.isComplete == true)
        #expect(model.reviewedCount == 4)
        #expect(model.count(for: .again) == 1)
        #expect(model.count(for: .hard) == 1)
        #expect(model.count(for: .good) == 1)
        #expect(model.count(for: .easy) == 1)
    }

    @Test func reviewAccuracyMath() {
        let cards = Array(FlashcardsMock.storeCards.prefix(4))
        let model = ReviewSessionModel(deckName: "At the store", cards: cards)
        #expect(model.accuracyPercent == 0)

        // 1 Again, 0 Hard, 2 Good, 1 Easy => (2 + 1) / 4 = 75%
        let ratings: [ReviewRating] = [.again, .good, .good, .easy]
        for rating in ratings {
            model.reveal()
            model.rate(rating)
        }

        #expect(model.accuracyPercent == 75)
    }
}
