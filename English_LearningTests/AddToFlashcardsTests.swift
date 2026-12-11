import Testing
@testable import English_Learning

struct AddToFlashcardsTests {

    @Test func draftInvalidWhenFrontIsEmpty() {
        let draft = CardDraft(
            front: "",
            back: "the sauna",
            lemma: "sauna",
            example: "Lauantaina illalla lämmitämme saunan kotona.",
            deckId: "deck-store",
            createReverse: true
        )
        #expect(draft.isValid == false)
    }

    @Test func draftInvalidWhenBackIsEmpty() {
        let draft = CardDraft(
            front: "saunan",
            back: "   ",
            lemma: "sauna",
            example: "",
            deckId: "deck-store",
            createReverse: false
        )
        #expect(draft.isValid == false)
    }

    @Test func draftValidWhenFrontAndBackAreFilled() {
        let draft = CardDraft(
            front: "saunan",
            back: "the sauna",
            lemma: "sauna",
            example: "Lauantaina illalla lämmitämme saunan kotona.",
            deckId: "deck-store",
            createReverse: true
        )
        #expect(draft.isValid == true)
    }
}
