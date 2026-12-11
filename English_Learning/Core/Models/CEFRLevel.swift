import Foundation

/// Common European Framework of Reference proficiency levels.
enum CEFRLevel: String, Codable, CaseIterable, Hashable, Sendable {
    case a1
    case a2
    case b1
    case b2
    case c1

    var code: String {
        rawValue.uppercased()
    }
}
