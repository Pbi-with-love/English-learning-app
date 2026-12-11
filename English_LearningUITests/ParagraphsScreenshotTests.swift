import XCTest

final class ParagraphsScreenshotTests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testParagraphsScreenshotsLight() throws {
        try captureAllScreens(style: "Light", suffix: "light")
    }

    @MainActor
    func testParagraphsScreenshotsDark() throws {
        try captureAllScreens(style: "Dark", suffix: "dark")
    }

    @MainActor
    private func captureAllScreens(style: String, suffix: String) throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleInterfaceStyle", style, "-skipOnboarding"]
        app.launch()

        // Switch to Read tab
        let readTab = app.buttons["tab.read"].firstMatch
        XCTAssertTrue(readTab.waitForExistence(timeout: 5), "Expected tab.read button")
        readTab.tap()

        let readRoot = app.descendants(matching: .any)["root.read"].firstMatch
        XCTAssertTrue(readRoot.waitForExistence(timeout: 5), "Expected Read root view")

        // 1. List (A2)
        let a2Filter = app.buttons["read.filter.a2"].firstMatch
        XCTAssertTrue(a2Filter.waitForExistence(timeout: 5))
        a2Filter.tap()
        let saunaCard = app.buttons["read.card.sauna"].firstMatch
        XCTAssertTrue(saunaCard.waitForExistence(timeout: 5))
        captureWindowScreenshot(app: app, named: "paragraphs-list-\(suffix)")

        // 2. List empty (C1)
        let c1Filter = app.buttons["read.filter.c1"].firstMatch
        XCTAssertTrue(c1Filter.waitForExistence(timeout: 5))
        c1Filter.tap()
        let emptyState = app.descendants(matching: .any)["read.emptyState"].firstMatch
        XCTAssertTrue(emptyState.waitForExistence(timeout: 5))
        captureWindowScreenshot(app: app, named: "paragraphs-list-empty-\(suffix)")

        // Back to A2 -> Open Reader
        a2Filter.tap()
        XCTAssertTrue(saunaCard.waitForExistence(timeout: 5))
        saunaCard.tap()

        let readerRoot = app.descendants(matching: .any)["reader.root"].firstMatch
        XCTAssertTrue(readerRoot.waitForExistence(timeout: 5))

        // 3. Reader (default, no word panel)
        captureWindowScreenshot(app: app, named: "paragraphs-reader-\(suffix)")

        // 4. Reader with meaning panel ("saunan")
        let saunanWord = app.buttons["reader.word.saunan"].firstMatch
        XCTAssertTrue(saunanWord.waitForExistence(timeout: 5))
        saunanWord.tap()
        XCTAssertTrue(app.descendants(matching: .any)["reader.wordPanel"].firstMatch.waitForExistence(timeout: 5))
        captureWindowScreenshot(app: app, named: "paragraphs-reader-word-panel-\(suffix)")

        // 5. Reader with translation visible
        let translationToggle = app.buttons["reader.translationToggle"].firstMatch
        XCTAssertTrue(translationToggle.waitForExistence(timeout: 5))
        translationToggle.tap()
        XCTAssertTrue(app.descendants(matching: .any)["reader.fullTranslation"].firstMatch.waitForExistence(timeout: 5))
        captureWindowScreenshot(app: app, named: "paragraphs-reader-translation-\(suffix)")

        // Open Quiz
        let takeQuizButton = app.buttons["reader.takeQuizButton"].firstMatch
        XCTAssertTrue(takeQuizButton.waitForExistence(timeout: 5))
        takeQuizButton.tap()

        let quizRoot = app.descendants(matching: .any)["quiz.root"].firstMatch
        XCTAssertTrue(quizRoot.waitForExistence(timeout: 5))

        // 6. Quiz correct (Q1, option 0 is correct)
        app.buttons["quiz.option.0"].firstMatch.tap()
        XCTAssertTrue(app.descendants(matching: .any)["quiz.feedbackCard"].firstMatch.waitForExistence(timeout: 5))
        captureWindowScreenshot(app: app, named: "paragraphs-quiz-correct-\(suffix)")

        // Advance to Q2
        let nextButton = app.buttons["quiz.nextButton"].firstMatch
        nextButton.tap()

        // 7. Quiz wrong (Q2, option 0 is wrong, option 1 is correct)
        app.buttons["quiz.option.0"].firstMatch.tap()
        XCTAssertTrue(app.descendants(matching: .any)["quiz.feedbackCard"].firstMatch.waitForExistence(timeout: 5))
        captureWindowScreenshot(app: app, named: "paragraphs-quiz-wrong-\(suffix)")

        // Advance to Q3 and finish
        nextButton.tap()
        app.buttons["quiz.option.0"].firstMatch.tap()
        XCTAssertTrue(app.descendants(matching: .any)["quiz.feedbackCard"].firstMatch.waitForExistence(timeout: 5))
        nextButton.tap()

        // 8. Quiz result
        let resultRoot = app.descendants(matching: .any)["quiz.result.root"].firstMatch
        XCTAssertTrue(resultRoot.waitForExistence(timeout: 5))
        captureWindowScreenshot(app: app, named: "paragraphs-quiz-result-\(suffix)")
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
}
