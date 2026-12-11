import Foundation

/// Participant in a scripted roleplay dialogue.
enum RoleplaySpeaker: String, Codable, Hashable, Sendable {
    case npc
    case user
}

/// Interactive exercise format for a learner turn in a roleplay dialogue.
enum ExerciseType: String, Codable, Hashable, Sendable, CaseIterable {
    case chooseReply = "choose_reply"
    case fillBlank = "fill_blank"
    case wordBank = "word_bank"
    case listenChoose = "listen_choose"
    case matchPairs = "match_pairs"
}

/// Target-word and English-meaning pair for `match_pairs` exercises.
struct MatchPair: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let target: String
    let meaning: String
}

/// Vocabulary entry taught in a roleplay lesson and offered for flashcard saving.
struct VocabItem: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let term: String
    let translation: String
    let lemma: String?
    let example: String?

    init(
        id: String,
        term: String,
        translation: String,
        lemma: String? = nil,
        example: String? = nil
    ) {
        self.id = id
        self.term = term
        self.translation = translation
        self.lemma = lemma
        self.example = example
    }
}

/// Single dialogue turn (NPC line or learner exercise) mirroring AGENTS.md §6.
struct RoleplayTurn: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let speaker: RoleplaySpeaker
    let text: String?
    let translation: String?
    let audio: String?
    let type: ExerciseType?
    let prompt: String?
    let options: [String]?
    let answer: Int?
    let answerWords: [String]?
    let pairs: [MatchPair]?
    let explanations: [String?]?
    let items: [String]?
    let canonicalReply: String?

    init(
        id: String,
        speaker: RoleplaySpeaker,
        text: String? = nil,
        translation: String? = nil,
        audio: String? = nil,
        type: ExerciseType? = nil,
        prompt: String? = nil,
        options: [String]? = nil,
        answer: Int? = nil,
        answerWords: [String]? = nil,
        pairs: [MatchPair]? = nil,
        explanations: [String?]? = nil,
        items: [String]? = nil,
        canonicalReply: String? = nil
    ) {
        self.id = id
        self.speaker = speaker
        self.text = text
        self.translation = translation
        self.audio = audio
        self.type = type
        self.prompt = prompt
        self.options = options
        self.answer = answer
        self.answerWords = answerWords
        self.pairs = pairs
        self.explanations = explanations
        self.items = items
        self.canonicalReply = canonicalReply
    }
}

/// Complete scripted roleplay dialogue with metadata and taught vocabulary.
struct RoleplayLesson: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let pair: LanguagePair
    let level: CEFRLevel
    let unit: String
    let title: String
    let subtitle: String
    let goal: String
    let iconName: String
    let turns: [RoleplayTurn]
    let vocabulary: [VocabItem]

    var userTurnCount: Int {
        turns.filter { $0.speaker == .user }.count
    }
}

/// Rendered dialogue bubble in the lesson player transcript.
struct ChatMessage: Identifiable, Hashable, Sendable {
    let id: String
    let speaker: RoleplaySpeaker
    let text: String
    let translation: String?
    let audio: String?
}

/// Result shown in the answer-feedback bottom sheet after tapping Check.
struct CheckFeedback: Equatable, Sendable {
    let isCorrect: Bool
    let correctAnswer: String
    let explanation: String?
    let items: [VocabItem]
}

/// Progression state of a lesson node on the path map.
enum LessonNodeState: String, Codable, Hashable, Sendable {
    case completed
    case current
    case locked
}

/// Lesson node displayed along a unit's winding path.
struct PathLessonNode: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let title: String
    let shortLabel: String
    let subtitle: String
    let goal: String
    let turnCount: Int
    let iconName: String
    var state: LessonNodeState
}

/// Unit grouping of lesson nodes on the Roleplay path map.
struct PathUnit: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let title: String
    let level: CEFRLevel
    let unlockHint: String?
    var lessons: [PathLessonNode]

    var completedCount: Int {
        lessons.filter { $0.state == .completed }.count
    }

    var isLocked: Bool {
        lessons.allSatisfy { $0.state == .locked }
    }
}
