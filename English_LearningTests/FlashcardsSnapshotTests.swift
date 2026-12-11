import AppKit
import SwiftUI
import XCTest
@testable import English_Learning

@MainActor
final class FlashcardsSnapshotTests: XCTestCase {

    private let phoneSize = CGSize(width: 393, height: 852)

    func testDeckListSnapshots() throws {
        try attachSnapshots(named: "deck-list") {
            phoneShell(selectedTab: .cards) {
                CardsRootView(model: DeckListModel(decks: FlashcardsMock.decks))
            }
        }
    }

    func testDeckListEmptySnapshots() throws {
        try attachSnapshots(named: "deck-list-empty") {
            phoneShell(selectedTab: .cards) {
                CardsRootView(model: DeckListModel(decks: []))
            }
        }
    }

    func testDeckDetailSnapshots() throws {
        try attachSnapshots(named: "deck-detail") {
            phoneShell(selectedTab: .cards) {
                DeckDetailView(deck: FlashcardsMock.storeDeck)
            }
        }
    }

    func testCardEditorSnapshots() throws {
        try attachSnapshots(named: "card-editor") {
            CardEditorSheet(
                pair: MockData.defaultPair,
                decks: FlashcardsMock.decks,
                selectedDeckId: FlashcardsMock.storeDeck.id,
                editingCard: FlashcardsMock.storeCards[0],
                onSave: { _, _, _ in }
            )
            .frame(width: phoneSize.width, height: phoneSize.height)
            .background(AppColors.surface)
        }
    }

    func testReviewFrontSnapshots() throws {
        try attachSnapshots(named: "review-front") {
            ReviewSessionView(
                deckName: FlashcardsMock.storeDeck.name,
                cards: FlashcardsMock.storeCards,
                onDone: {}
            )
            .frame(width: phoneSize.width, height: phoneSize.height)
            .background(AppColors.surface)
        }
    }

    func testReviewRevealedSnapshots() throws {
        try attachSnapshots(named: "review-revealed") {
            let model = ReviewSessionModel(
                deckName: FlashcardsMock.storeDeck.name,
                cards: FlashcardsMock.storeCards
            )
            model.reveal()
            return ReviewSessionView(model: model, onDone: {})
                .frame(width: phoneSize.width, height: phoneSize.height)
                .background(AppColors.surface)
        }
    }

    func testReviewSummarySnapshots() throws {
        try attachSnapshots(named: "review-summary") {
            let model = ReviewSessionModel(
                deckName: FlashcardsMock.storeDeck.name,
                cards: Array(FlashcardsMock.storeCards.prefix(4))
            )
            let ratings: [ReviewRating] = [.again, .hard, .good, .easy]
            for rating in ratings {
                model.reveal()
                model.rate(rating)
            }
            return ReviewSummaryView(model: model, onDone: {})
                .frame(width: phoneSize.width, height: phoneSize.height)
                .background(AppColors.surface)
        }
    }

    // MARK: - Helpers

    private func phoneShell<Content: View>(
        selectedTab: AppTab,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(spacing: 0) {
            content()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            BottomTabBar(selection: .constant(selectedTab))
        }
        .frame(width: phoneSize.width, height: phoneSize.height)
        .background(AppColors.surface)
    }

    private func attachSnapshots<V: View>(
        named baseName: String,
        @ViewBuilder content: () -> V
    ) throws {
        try renderAndAttach(content: content(), colorScheme: .light, name: "\(baseName)-light")
        try renderAndAttach(content: content(), colorScheme: .dark, name: "\(baseName)-dark")
    }

    private func renderAndAttach<V: View>(
        content: V,
        colorScheme: ColorScheme,
        name: String
    ) throws {
        let settings = AppSettings()
        let wrapped = content
            .environment(settings)
            .environment(\.colorScheme, colorScheme)
            .frame(width: phoneSize.width, height: phoneSize.height)

        let appearanceName: NSAppearance.Name = colorScheme == .dark ? .darkAqua : .aqua
        let appearance = NSAppearance(named: appearanceName)

        let hostingView = NSHostingView(rootView: wrapped)
        hostingView.frame = NSRect(origin: .zero, size: phoneSize)
        hostingView.appearance = appearance

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: phoneSize),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.appearance = appearance
        window.contentView = hostingView
        window.layoutIfNeeded()
        hostingView.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05))
        hostingView.layoutSubtreeIfNeeded()

        let rep = try XCTUnwrap(
            hostingView.bitmapImageRepForCachingDisplay(in: hostingView.bounds),
            "Failed to allocate bitmap rep for \(name)"
        )
        hostingView.cacheDisplay(in: hostingView.bounds, to: rep)

        let pngData = try XCTUnwrap(
            rep.representation(using: .png, properties: [:]),
            "Failed to encode PNG for \(name)"
        )

        let attachment = XCTAttachment(data: pngData, uniformTypeIdentifier: "public.png")
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
