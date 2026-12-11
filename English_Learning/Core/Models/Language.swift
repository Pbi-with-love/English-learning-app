import Foundation

/// Supported learning languages.
enum Language: String, Codable, Hashable, Sendable, CaseIterable {
    case en
    case fi

    var displayName: String {
        switch self {
        case .en: "English"
        case .fi: "Finnish"
        }
    }

    var code: String {
        rawValue.uppercased()
    }
}

/// Configured direction between the learner's known language and target language.
struct LanguagePair: Codable, Hashable, Sendable {
    let source: Language
    let target: Language

    var targetLabel: String {
        target.displayName
    }

    var sourceLabel: String {
        source.displayName
    }

    var frontFieldLabel: String {
        "Front (\(target.displayName))"
    }

    var backFieldLabel: String {
        "Back (\(source.displayName))"
    }

    var shortLabel: String {
        "\(source.code) ↔ \(target.code)"
    }
}
