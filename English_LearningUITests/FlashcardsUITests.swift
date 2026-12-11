import XCTest

final class FlashcardsUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testReviewFlowFromDeckToSummaryAndDone() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-skipOnboarding"]
        app.launch()

        // Switch to Cards tab
        let cardsTab = app.buttons["tab.cards"].firstMatch
        XCTAssertTrue(cardsTab.waitForExistence(timeout: 10), "Expected tab.cards button")
        cardsTab.tap()

        let cardsRoot = app.descendants(matching: .any)["root.cards"].firstMatch
        XCTAssertTrue(cardsRoot.waitForExistence(timeout: 5), "Expected Cards deck list root")

        // Open "At the store" deck
        let storeDeck = app.buttons["cards.deckRow.deck-store"].firstMatch
        XCTAssertTrue(storeDeck.waitForExistence(timeout: 5), "Expected 'At the store' deck row")
        storeDeck.tap()

        let detailRoot = app.descendants(matching: .any)["deckDetail.root"].firstMatch
        XCTAssertTrue(detailRoot.waitForExistence(timeout: 5), "Expected Deck Detail root")

        // Start Review session
        let reviewButton = app.buttons["deckDetail.reviewButton"].firstMatch
        XCTAssertTrue(reviewButton.waitForExistence(timeout: 5), "Expected Review CTA button")
        reviewButton.tap()

        let reviewRoot = app.descendants(matching: .any)["review.root"].firstMatch
        XCTAssertTrue(reviewRoot.waitForExistence(timeout: 5), "Expected Review session root")

        // Tab bar must be hidden during full-screen review
        XCTAssertFalse(app.buttons["tab.cards"].firstMatch.exists, "Tab bar should be hidden in review session")

        // Rating buttons must not appear before reveal
        XCTAssertFalse(app.buttons["review.rate.good"].firstMatch.exists, "Rating buttons should appear only after reveal")

        // Reveal and rate Good for all cards in the session
        var ratedCount = 0
        let maxCards = 10
        while ratedCount < maxCards {
            let showAnswer = app.buttons["review.showAnswerButton"].firstMatch
            guard showAnswer.waitForExistence(timeout: 2) else { break }
            showAnswer.tap()

            let goodButton = app.buttons["review.rate.good"].firstMatch
            XCTAssertTrue(goodButton.waitForExistence(timeout: 5), "Expected Good rating button after reveal")
            goodButton.tap()
            ratedCount += 1
        }

        XCTAssertGreaterThanOrEqual(ratedCount, 1, "Expected to rate at least one card")

        // Summary should appear after the last card
        let summaryRoot = app.descendants(matching: .any)["reviewSummary.root"].firstMatch
        XCTAssertTrue(summaryRoot.waitForExistence(timeout: 5), "Expected Review Summary after last card")

        // Done returns to the deck list with tab bar visible
        let doneButton = app.buttons["reviewSummary.doneButton"].firstMatch
        XCTAssertTrue(doneButton.waitForExistence(timeout: 5), "Expected Done button on summary")
        doneButton.tap()

        XCTAssertTrue(cardsRoot.waitForExistence(timeout: 5), "Expected return to Cards deck list")
        XCTAssertTrue(app.buttons["tab.cards"].firstMatch.waitForExistence(timeout: 5), "Expected tab bar visible on deck list")
    }
}
