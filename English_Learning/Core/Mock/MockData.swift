import Foundation

/// Sample en→fi data aligned with the NordicLingo mockups for the UI-only phase.
enum MockData {
    static let defaultPair = LanguagePair(source: .en, target: .fi)

    static let decks: [DeckSummary] = [
        DeckSummary(
            id: "deck-store",
            name: "At the store",
            pair: defaultPair,
            cardCount: 38,
            dueCount: 12,
            isBuiltIn: false,
            systemImage: "bag"
        ),
        DeckSummary(
            id: "deck-everyday",
            name: "Everyday Finnish",
            pair: defaultPair,
            cardCount: 54,
            dueCount: 8,
            isBuiltIn: false,
            systemImage: "bubble.left.and.bubble.right"
        ),
        DeckSummary(
            id: "deck-cafe",
            name: "Café & food",
            pair: defaultPair,
            cardCount: 22,
            dueCount: 4,
            isBuiltIn: false,
            systemImage: "cup.and.saucer"
        )
    ]

    static let cards: [CardItem] = [
        CardItem(
            id: "card-kauramaito",
            front: "kauramaito",
            back: "oat milk",
            lemma: "kauramaito",
            example: "Onko teillä kauramaitoa?",
            statusText: "New · due today"
        ),
        CardItem(
            id: "card-kuitti",
            front: "kuitti",
            back: "receipt",
            lemma: "kuitti",
            example: "Haluatteko kuitin?",
            statusText: "Learning · in 6m"
        ),
        CardItem(
            id: "card-muovikassi",
            front: "muovikassi",
            back: "plastic bag",
            lemma: "muovikassi",
            example: "Tarvitsen muovikassin.",
            statusText: "Review · in 3 days"
        ),
        CardItem(
            id: "card-korttimaksu",
            front: "korttimaksu",
            back: "card payment",
            lemma: "korttimaksu",
            example: "Käykö teillä korttimaksu?",
            statusText: "Review · in 6 days"
        ),
        CardItem(
            id: "card-alennus",
            front: "alennus",
            back: "discount",
            lemma: "alennus",
            example: "Onko tämä alennuksessa?",
            statusText: "New · due today"
        )
    ]

    static let sampleDraft = CardDraft(
        front: "saunan",
        back: "the sauna",
        lemma: "sauna",
        example: "Lauantaina illalla lämmitämme saunan kotona.",
        deckId: decks[0].id,
        createReverse: true
    )
}
