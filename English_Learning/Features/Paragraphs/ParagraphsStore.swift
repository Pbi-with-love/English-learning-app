import Foundation

/// Observable state store for the Read tab's paragraph list, level filter, and quiz scores.
@MainActor
@Observable
final class ParagraphsStore {
    let paragraphs: [ParagraphItem]
    private(set) var selectedFilter: ParagraphLevelFilter = .level(.a2)
    private(set) var scoresByParagraphId: [String: Int]

    init(
        paragraphs: [ParagraphItem] = ParagraphMockData.paragraphs,
        initialScores: [String: Int] = ParagraphMockData.initialScores
    ) {
        self.paragraphs = paragraphs
        self.scoresByParagraphId = initialScores
    }

    var filteredParagraphs: [ParagraphItem] {
        switch selectedFilter {
        case .all:
            paragraphs
        case .level(let level):
            paragraphs.filter { $0.level == level }
        }
    }

    func selectFilter(_ filter: ParagraphLevelFilter) {
        selectedFilter = filter
    }

    func score(for paragraphId: String) -> Int? {
        scoresByParagraphId[paragraphId]
    }

    func recordScore(_ score: Int, for paragraphId: String) {
        scoresByParagraphId[paragraphId] = score
    }
}
