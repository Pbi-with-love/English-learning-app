import Foundation

/// Learning state category for a mock flashcard.
enum FlashcardStatusKind: String, Hashable, Sendable {
    case new
    case learning
    case review

    var title: String {
        switch self {
        case .new: "New"
        case .learning: "Learning"
        case .review: "Review"
        }
    }
}

/// Visual accent palette for deck badges and headers.
enum DeckAccent: String, Hashable, Sendable, CaseIterable {
    case blue
    case teal
    case terracotta
}

/// FSRS review rating options displayed after revealing a flashcard.
enum ReviewRating: String, CaseIterable, Hashable, Sendable {
    case again
    case hard
    case good
    case easy

    var title: String {
        switch self {
        case .again: "Again"
        case .hard: "Hard"
        case .good: "Good"
        case .easy: "Easy"
        }
    }

    var mockInterval: String {
        switch self {
        case .again: "<1m"
        case .hard: "6m"
        case .good: "1d"
        case .easy: "4d"
        }
    }
}

/// Mock flashcard model for the Flashcards UI phase.
struct FlashcardItem: Identifiable, Hashable, Sendable {
    let id: String
    var front: String
    var back: String
    var lemma: String?
    var example: String?
    var exampleTranslation: String?
    var statusKind: FlashcardStatusKind
    var statusDetail: String

    var statusTitle: String {
        statusKind.title
    }

    init(
        id: String,
        front: String,
        back: String,
        lemma: String? = nil,
        example: String? = nil,
        exampleTranslation: String? = nil,
        statusKind: FlashcardStatusKind = .new,
        statusDetail: String = "due today"
    ) {
        self.id = id
        self.front = front
        self.back = back
        self.lemma = lemma
        self.example = example
        self.exampleTranslation = exampleTranslation
        self.statusKind = statusKind
        self.statusDetail = statusDetail
    }
}

/// Mock user deck containing cards and summary counts.
struct FlashcardDeck: Identifiable, Hashable, Sendable {
    let id: String
    var name: String
    var pair: LanguagePair
    var systemImage: String
    var accent: DeckAccent
    var cards: [FlashcardItem]
    var displayCardCount: Int
    var dueCount: Int
}

/// Mock built-in recommended deck offered for quick addition.
struct RecommendedDeck: Identifiable, Hashable, Sendable {
    let id: String
    var name: String
    var subtitle: String
    var level: CEFRLevel
    var systemImage: String
    var accent: DeckAccent
    var cardCount: Int
}

/// Mock data aligned with the NordicLingo Flashcards mockups.
enum FlashcardsMock {
    static let storeCards: [FlashcardItem] = [
        FlashcardItem(
            id: "card-kauramaito",
            front: "kauramaito",
            back: "oat milk",
            lemma: "kaura + maito",
            example: "Onko teillä kauramaitoa?",
            exampleTranslation: "Do you have oat milk?",
            statusKind: .new,
            statusDetail: "due today"
        ),
        FlashcardItem(
            id: "card-kuitti",
            front: "kuitti",
            back: "receipt",
            lemma: "kuitti",
            example: "Haluatteko kuitin?",
            exampleTranslation: "Would you like a receipt?",
            statusKind: .learning,
            statusDetail: "in 6m"
        ),
        FlashcardItem(
            id: "card-muovikassi",
            front: "muovikassi",
            back: "plastic bag",
            lemma: "muovi + kassi",
            example: "Tarvitsen muovikassin.",
            exampleTranslation: "I need a plastic bag.",
            statusKind: .review,
            statusDetail: "in 3 days"
        ),
        FlashcardItem(
            id: "card-korttimaksu",
            front: "korttimaksu",
            back: "card payment",
            lemma: "kortti + maksu",
            example: "Käykö teillä korttimaksu?",
            exampleTranslation: "Do you accept card payment?",
            statusKind: .review,
            statusDetail: "in 6 days"
        ),
        FlashcardItem(
            id: "card-alennus",
            front: "alennus",
            back: "discount",
            lemma: "alennus",
            example: "Onko tämä alennuksessa?",
            exampleTranslation: "Is this on sale?",
            statusKind: .new,
            statusDetail: "due today"
        )
    ]

    static let everydayCards: [FlashcardItem] = [
        FlashcardItem(
            id: "card-huomenta",
            front: "huomenta",
            back: "good morning",
            lemma: "huomen",
            example: "Huomenta! Miten nukuit?",
            exampleTranslation: "Good morning! How did you sleep?",
            statusKind: .new,
            statusDetail: "due today"
        ),
        FlashcardItem(
            id: "card-kiitos-paljon",
            front: "kiitos paljon",
            back: "thank you very much",
            lemma: "kiitos",
            example: "Kiitos paljon avusta!",
            exampleTranslation: "Thank you very much for the help!",
            statusKind: .learning,
            statusDetail: "in 6m"
        ),
        FlashcardItem(
            id: "card-anteeksi",
            front: "anteeksi",
            back: "excuse me / sorry",
            lemma: "anteeksi",
            example: "Anteeksi, missä rautatieasema on?",
            exampleTranslation: "Excuse me, where is the train station?",
            statusKind: .review,
            statusDetail: "in 3 days"
        )
    ]

    static let cafeCards: [FlashcardItem] = [
        FlashcardItem(
            id: "card-kahvi",
            front: "kahvi",
            back: "coffee",
            lemma: "kahvi",
            example: "Yksi kahvi kauramaidolla, kiitos.",
            exampleTranslation: "One coffee with oat milk, please.",
            statusKind: .new,
            statusDetail: "due today"
        ),
        FlashcardItem(
            id: "card-korvapuusti",
            front: "korvapuusti",
            back: "cinnamon bun",
            lemma: "korva + puusti",
            example: "Haluaisin tuoreen korvapuustin.",
            exampleTranslation: "I would like a fresh cinnamon bun.",
            statusKind: .learning,
            statusDetail: "in 6m"
        ),
        FlashcardItem(
            id: "card-lasku",
            front: "lasku",
            back: "bill / check",
            lemma: "lasku",
            example: "Saisinko laskun, kiitos?",
            exampleTranslation: "Could I have the bill, please?",
            statusKind: .review,
            statusDetail: "in 6 days"
        )
    ]

    static let storeDeck = FlashcardDeck(
        id: "deck-store",
        name: "At the store",
        pair: MockData.defaultPair,
        systemImage: "bag",
        accent: .blue,
        cards: storeCards,
        displayCardCount: 38,
        dueCount: 12
    )

    static let decks: [FlashcardDeck] = [
        storeDeck,
        FlashcardDeck(
            id: "deck-everyday",
            name: "Everyday Finnish",
            pair: MockData.defaultPair,
            systemImage: "bubble.left.and.bubble.right",
            accent: .teal,
            cards: everydayCards,
            displayCardCount: 54,
            dueCount: 8
        ),
        FlashcardDeck(
            id: "deck-cafe",
            name: "Café & food",
            pair: MockData.defaultPair,
            systemImage: "cup.and.saucer",
            accent: .terracotta,
            cards: cafeCards,
            displayCardCount: 22,
            dueCount: 4
        )
    ]

    static let recommendedDecks: [RecommendedDeck] = [
        RecommendedDeck(
            id: "rec-100-common",
            name: "100 common words",
            subtitle: "Essential verbs & nouns",
            level: .a1,
            systemImage: "sparkles",
            accent: .teal,
            cardCount: 100
        ),
        RecommendedDeck(
            id: "rec-work-office",
            name: "Work & office",
            subtitle: "Meetings, email & schedules",
            level: .b1,
            systemImage: "briefcase",
            accent: .terracotta,
            cardCount: 45
        )
    ]

    static let deckIconOptions: [String] = [
        "bag",
        "book",
        "cup.and.saucer",
        "bubble.left.and.bubble.right",
        "briefcase",
        "airplane",
        "heart",
        "star"
    ]

    /// Starter sample cards created when adding a recommended deck.
    static func sampleCards(for recommended: RecommendedDeck) -> [FlashcardItem] {
        switch recommended.id {
        case "rec-100-common":
            [
                FlashcardItem(
                    id: "rec-100-olla",
                    front: "olla",
                    back: "to be",
                    lemma: "olla",
                    example: "Minä olen opiskelija.",
                    exampleTranslation: "I am a student.",
                    statusKind: .new,
                    statusDetail: "due today"
                ),
                FlashcardItem(
                    id: "rec-100-talo",
                    front: "talo",
                    back: "house",
                    lemma: "talo",
                    example: "Talo on järven rannalla.",
                    exampleTranslation: "The house is by the lake.",
                    statusKind: .new,
                    statusDetail: "due today"
                ),
                FlashcardItem(
                    id: "rec-100-hyva",
                    front: "hyvä",
                    back: "good",
                    lemma: "hyvä",
                    example: "Tämä kirja on todella hyvä.",
                    exampleTranslation: "This book is really good.",
                    statusKind: .new,
                    statusDetail: "due today"
                )
            ]
        case "rec-work-office":
            [
                FlashcardItem(
                    id: "rec-work-kokous",
                    front: "kokous",
                    back: "meeting",
                    lemma: "kokous",
                    example: "Kokous alkaa kymmeneltä.",
                    exampleTranslation: "The meeting starts at ten.",
                    statusKind: .new,
                    statusDetail: "due today"
                ),
                FlashcardItem(
                    id: "rec-work-aikataulu",
                    front: "aikataulu",
                    back: "schedule",
                    lemma: "aika + taulu",
                    example: "Mikä on projektin aikataulu?",
                    exampleTranslation: "What is the project schedule?",
                    statusKind: .new,
                    statusDetail: "due today"
                ),
                FlashcardItem(
                    id: "rec-work-sahkoposti",
                    front: "sähköposti",
                    back: "email",
                    lemma: "sähkö + posti",
                    example: "Lähetän sinulle sähköpostin tänään.",
                    exampleTranslation: "I will send you an email today.",
                    statusKind: .new,
                    statusDetail: "due today"
                )
            ]
        default:
            []
        }
    }
}
