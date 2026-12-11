import XCTest

final class FlashcardsScreenshotTests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testFlashcardsFlowScreenshotsLight() throws {
        try runFlashcardsFlowScreenshots(appearance: "Light", suffix: "light")
    }

    @MainActor
    func testFlashcardsFlowScreenshotsDark() throws {
        try runFlashcardsFlowScreenshots(appearance: "Dark", suffix: "dark")
    }

    @MainActor
    func testDeckListEmptyLight() throws {
        try runEmptyDeckListScreenshot(appearance: "Light", suffix: "light")
    }

    @MainActor
    func testDeckListEmptyDark() throws {
        try runEmptyDeckListScreenshot(appearance: "Dark", suffix: "dark")
    }

    // MARK: - Helpers

    @MainActor
    private func runFlashcardsFlowScreenshots(appearance: String, suffix: String) throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleInterfaceStyle", appearance, "-skipOnboarding"]
        app.launch()

        // 1. Deck list
        let cardsTab = app.buttons["tab.cards"].firstMatch
        XCTAssertTrue(cardsTab.waitForExistence(timeout: 10), "Expected tab.cards")
        cardsTab.tap()

        let cardsRoot = app.descendants(matching: .any)["root.cards"].firstMatch
        XCTAssertTrue(cardsRoot.waitForExistence(timeout: 5), "Expected root.cards")
        captureWindowScreenshot(app: app, named: "deck-list-\(suffix)")

        // 2. Deck detail
        let storeDeck = app.buttons["cards.deckRow.deck-store"].firstMatch
        XCTAssertTrue(storeDeck.waitForExistence(timeout: 5), "Expected At the store deck row")
        storeDeck.tap()

        let detailRoot = app.descendants(matching: .any)["deckDetail.root"].firstMatch
        XCTAssertTrue(detailRoot.waitForExistence(timeout: 5), "Expected deckDetail.root")
        captureWindowScreenshot(app: app, named: "deck-detail-\(suffix)")

        // 3. Card editor (edit mode on first card)
        let firstCard = app.buttons["deckDetail.cardRow.card-kauramaito"].firstMatch
        XCTAssertTrue(firstCard.waitForExistence(timeout: 5), "Expected kauramaito card row")
        firstCard.tap()

        let editorRoot = app.descendants(matching: .any)["cardEditor.root"].firstMatch
        XCTAssertTrue(editorRoot.waitForExistence(timeout: 5), "Expected cardEditor.root")
        captureSheetOrWindowScreenshot(app: app, named: "card-editor-\(suffix)")

        let cancelButton = app.buttons["cardEditor.cancelButton"].firstMatch
        XCTAssertTrue(cancelButton.waitForExistence(timeout: 5), "Expected cardEditor.cancelButton")
        cancelButton.tap()
        XCTAssertTrue(detailRoot.waitForExistence(timeout: 5), "Expected return to deck detail")

        // 4. Review (front)
        let reviewButton = app.buttons["deckDetail.reviewButton"].firstMatch
        XCTAssertTrue(reviewButton.waitForExistence(timeout: 5), "Expected deckDetail.reviewButton")
        reviewButton.tap()

        let reviewRoot = app.descendants(matching: .any)["review.root"].firstMatch
        XCTAssertTrue(reviewRoot.waitForExistence(timeout: 5), "Expected review.root")
        captureWindowScreenshot(app: app, named: "review-front-\(suffix)")

        // 5. Review (revealed)
        let showAnswer = app.buttons["review.showAnswerButton"].firstMatch
        XCTAssertTrue(showAnswer.waitForExistence(timeout: 5), "Expected review.showAnswerButton")
        showAnswer.tap()

        let goodButton = app.buttons["review.rate.good"].firstMatch
        XCTAssertTrue(goodButton.waitForExistence(timeout: 5), "Expected review.rate.good after reveal")
        captureWindowScreenshot(app: app, named: "review-revealed-\(suffix)")

        // 6. Complete remaining cards -> Review summary
        goodButton.tap()
        var remaining = 0
        while remaining < 10 {
            let nextShow = app.buttons["review.showAnswerButton"].firstMatch
            guard nextShow.waitForExistence(timeout: 2) else { break }
            nextShow.tap()
            let nextGood = app.buttons["review.rate.good"].firstMatch
            XCTAssertTrue(nextGood.waitForExistence(timeout: 5), "Expected Good button")
            nextGood.tap()
            remaining += 1
        }

        let summaryRoot = app.descendants(matching: .any)["reviewSummary.root"].firstMatch
        XCTAssertTrue(summaryRoot.waitForExistence(timeout: 5), "Expected reviewSummary.root")
        captureWindowScreenshot(app: app, named: "review-summary-\(suffix)")
    }

    @MainActor
    private func runEmptyDeckListScreenshot(appearance: String, suffix: String) throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleInterfaceStyle", appearance, "-skipOnboarding", "-emptyDecks"]
        app.launch()

        let cardsTab = app.buttons["tab.cards"].firstMatch
        XCTAssertTrue(cardsTab.waitForExistence(timeout: 10), "Expected tab.cards")
        cardsTab.tap()

        let emptyState = app.descendants(matching: .any)["cards.emptyState"].firstMatch
        XCTAssertTrue(emptyState.waitForExistence(timeout: 5), "Expected cards.emptyState")
        captureWindowScreenshot(app: app, named: "deck-list-empty-\(suffix)")
    }

    @MainActor
    private func captureWindowScreenshot(app: XCUIApplication, named name: String) {
        let window = app.windows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 5), "Expected app window for screenshot \(name)")
        let attachment = XCTAttachment(screenshot: window.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    private func captureSheetOrWindowScreenshot(app: XCUIApplication, named name: String) {
        let sheet = app.sheets.firstMatch
        if sheet.waitForExistence(timeout: 2) {
            let attachment = XCTAttachment(screenshot: sheet.screenshot())
            attachment.name = name
            attachment.lifetime = .keepAlways
            add(attachment)
            return
        }
        captureWindowScreenshot(app: app, named: name)
    }
}
