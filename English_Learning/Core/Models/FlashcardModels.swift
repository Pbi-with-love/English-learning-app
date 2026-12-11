import Foundation

/// Lightweight deck summary for the UI-only phase before SwiftData persistence is wired.
struct DeckSummary: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let pair: LanguagePair
    let cardCount: Int
    let dueCount: Int
    let isBuiltIn: Bool
    let systemImage: String
}

/// Lightweight flashcard item for deck detail and review previews.
struct CardItem: Identifiable, Hashable, Sendable {
    let id: String
    let front: String
    let back: String
    let lemma: String?
    let example: String?
    let statusText: String
}

/// Editable draft used by the Add to Flashcards sheet.
struct CardDraft: Hashable, Sendable {
    var front: String
    var back: String
    var lemma: String
    var example: String
    var deckId: String
    var createReverse: Bool

    /// Requires non-whitespace front and back text before allowing submission.
    var isValid: Bool {
        !front.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !back.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
