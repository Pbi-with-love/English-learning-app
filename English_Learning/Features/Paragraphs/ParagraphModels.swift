import SwiftUI

/// Topic category badge for a reading paragraph.
enum ParagraphTopic: String, Codable, Hashable, Sendable {
    case dailyLife = "Daily life"
    case culture = "Culture"
    case nature = "Nature"
    case work = "Work"
}

/// Filter options for the Read tab's CEFR level segmented control.
enum ParagraphLevelFilter: Hashable, Sendable {
    case all
    case level(CEFRLevel)

    static let allFilters: [ParagraphLevelFilter] = [.all] + CEFRLevel.allCases.map { .level($0) }

    var title: String {
        switch self {
        case .all:
            "All"
        case .level(let level):
            level.code
        }
    }

    var accessibilityIdentifier: String {
        switch self {
        case .all:
            "read.filter.all"
        case .level(let level):
            "read.filter.\(level.rawValue)"
        }
    }
}

/// Dictionary gloss for an inflected word form inside a reading passage.
struct WordGloss: Hashable, Sendable {
    let lemma: String
    let meaning: String
}

/// Single tokenized word with surrounding punctuation detached from the tappable label.
struct WordToken: Identifiable, Hashable, Sendable {
    let id: String
    let word: String
    let leadingPunctuation: String
    let trailingPunctuation: String
    let sentence: String
}

/// Splits Finnish paragraphs into tappable word tokens while keeping punctuation outside the word button.
enum ParagraphTokenizer {
    static func tokenize(paragraph: String, paragraphIndex: Int = 0) -> [WordToken] {
        let sentences = splitSentences(in: paragraph)
        var tokens: [WordToken] = []
        var nextId = 0

        for sentence in sentences {
            let rawPieces = sentence.split(whereSeparator: { $0.isWhitespace })
            for rawPiece in rawPieces {
                let piece = String(rawPiece)
                let (leading, core, trailing) = separatePunctuation(from: piece)
                guard !core.isEmpty else { continue }
                tokens.append(
                    WordToken(
                        id: "p\(paragraphIndex)-t\(nextId)",
                        word: core,
                        leadingPunctuation: leading,
                        trailingPunctuation: trailing,
                        sentence: sentence
                    )
                )
                nextId += 1
            }
        }

        return tokens
    }

    private static func splitSentences(in paragraph: String) -> [String] {
        var result: [String] = []
        var current = ""

        for character in paragraph {
            current.append(character)
            if character == "." || character == "!" || character == "?" {
                let trimmed = current.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    result.append(trimmed)
                }
                current = ""
            }
        }

        let remainder = current.trimmingCharacters(in: .whitespacesAndNewlines)
        if !remainder.isEmpty {
            result.append(remainder)
        }

        return result
    }

    private static func separatePunctuation(from raw: String) -> (String, String, String) {
        var characters = Array(raw)
        var leading = ""
        var trailing = ""

        while let first = characters.first, first.isPunctuation {
            leading.append(first)
            characters.removeFirst()
        }

        while let last = characters.last, last.isPunctuation {
            trailing.insert(last, at: trailing.startIndex)
            characters.removeLast()
        }

        return (leading, String(characters), trailing)
    }
}

/// Three-choice comprehension question tied to an evidence quote in the passage.
struct ParagraphQuizQuestion: Identifiable, Hashable, Sendable {
    let id: String
    let prompt: String
    let options: [String]
    let correctIndex: Int
    let evidenceQuote: String
}

/// Reading passage model with segmented paragraphs, word glossary, translation, and comprehension quiz.
struct ParagraphItem: Identifiable, Hashable, Sendable {
    let id: String
    let topic: ParagraphTopic
    let level: CEFRLevel
    let readTime: String
    let targetTitle: String
    let translatedTitle: String
    let paragraphs: [String]
    let fullTranslation: String
    let glossary: [String: WordGloss]
    let questions: [ParagraphQuizQuestion]
    let audioDurationSeconds: Int
}

/// Three reading text-size presets toggled by the Reader's "Aa" button.
enum TextSizeStep: Int, CaseIterable, Hashable, Sendable {
    case regular = 0
    case large = 1
    case extraLarge = 2

    var next: TextSizeStep {
        switch self {
        case .regular: .large
        case .large: .extraLarge
        case .extraLarge: .regular
        }
    }

    var readingFont: Font {
        switch self {
        case .regular:
            AppTypography.bodyLg
        case .large:
            .system(size: 20, weight: .regular, design: .default)
        case .extraLarge:
            .system(size: 23, weight: .regular, design: .default)
        }
    }

    var accessibilityLabel: String {
        switch self {
        case .regular: "Standard"
        case .large: "Large"
        case .extraLarge: "Extra large"
        }
    }
}
