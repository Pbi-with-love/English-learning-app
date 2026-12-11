import XCTest

final class ParagraphsUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testReadParagraphWordLookupAddCardAndQuizFlow() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleInterfaceStyle", "Light", "-skipOnboarding"]
        app.launch()

        // Navigate to Read tab
        let readTab = app.buttons["tab.read"].firstMatch
        XCTAssertTrue(readTab.waitForExistence(timeout: 5), "Expected tab.read button")
        readTab.tap()

        let readRoot = app.descendants(matching: .any)["root.read"].firstMatch
        XCTAssertTrue(readRoot.waitForExistence(timeout: 5), "Expected Read root view")

        // Select A2 filter and open Lauantai saunassa
        let a2Filter = app.buttons["read.filter.a2"].firstMatch
        XCTAssertTrue(a2Filter.waitForExistence(timeout: 5), "Expected A2 filter chip")
        a2Filter.tap()

        let saunaCard = app.buttons["read.card.sauna"].firstMatch
        XCTAssertTrue(saunaCard.waitForExistence(timeout: 5), "Expected Lauantai saunassa card")
        saunaCard.tap()

        // Reader is pushed and tab bar is hidden
        let readerRoot = app.descendants(matching: .any)["reader.root"].firstMatch
        XCTAssertTrue(readerRoot.waitForExistence(timeout: 5), "Expected reader root view")
        XCTAssertFalse(app.buttons["tab.read"].exists, "Expected tab bar to be hidden in reader")

        // Tap "saunan" and verify meaning panel shows base "sauna"
        let saunanWord = app.buttons["reader.word.saunan"].firstMatch
        XCTAssertTrue(saunanWord.waitForExistence(timeout: 5), "Expected tappable word 'saunan'")
        saunanWord.tap()

        let wordPanel = app.descendants(matching: .any)["reader.wordPanel"].firstMatch
        XCTAssertTrue(wordPanel.waitForExistence(timeout: 5), "Expected word meaning panel")

        let lemmaText = app.descendants(matching: .any)["reader.wordPanel.lemma"].firstMatch
        XCTAssertTrue(lemmaText.waitForExistence(timeout: 5), "Expected base form label in meaning panel")
        let lemmaValue = (lemmaText.value as? String) ?? lemmaText.label
        XCTAssertTrue(lemmaValue.contains("sauna"), "Expected lemma label to contain 'sauna', got '\(lemmaValue)'")

        // Tap + Cards -> Add to flashcards sheet -> Add
        let addCardsButton = app.buttons["reader.wordPanel.addCardsButton"].firstMatch
        XCTAssertTrue(addCardsButton.waitForExistence(timeout: 5), "Expected + Cards button")
        addCardsButton.tap()

        let submitButton = app.buttons["addToFlashcards.submitButton"].firstMatch
        XCTAssertTrue(submitButton.waitForExistence(timeout: 5), "Expected AddToFlashcardsSheet submit button")
        submitButton.tap()

        // Take the quiz (3 questions)
        let takeQuizButton = app.buttons["reader.takeQuizButton"].firstMatch
        XCTAssertTrue(takeQuizButton.waitForExistence(timeout: 5), "Expected Take the quiz button")
        takeQuizButton.tap()

        let quizRoot = app.descendants(matching: .any)["quiz.root"].firstMatch
        XCTAssertTrue(quizRoot.waitForExistence(timeout: 5), "Expected quiz root view")
        XCTAssertFalse(app.buttons["tab.read"].exists, "Expected tab bar to be hidden in quiz")

        // Answer Question 1 (option 0 is correct)
        let nextButton = app.buttons["quiz.nextButton"].firstMatch
        XCTAssertTrue(nextButton.waitForExistence(timeout: 5), "Expected quiz next button")
        XCTAssertFalse(nextButton.isEnabled, "Expected Next button disabled before choosing an answer")

        app.buttons["quiz.option.0"].firstMatch.tap()
        XCTAssertTrue(app.descendants(matching: .any)["quiz.feedbackCard"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(nextButton.isEnabled, "Expected Next button enabled after choosing an answer")
        nextButton.tap()

        // Answer Question 2 (option 1 is correct)
        XCTAssertFalse(nextButton.isEnabled, "Expected Next button disabled on Q2 before answering")
        app.buttons["quiz.option.1"].firstMatch.tap()
        XCTAssertTrue(app.descendants(matching: .any)["quiz.feedbackCard"].firstMatch.waitForExistence(timeout: 5))
        nextButton.tap()

        // Answer Question 3 (option 0 is correct)
        XCTAssertFalse(nextButton.isEnabled, "Expected See result button disabled on Q3 before answering")
        app.buttons["quiz.option.0"].firstMatch.tap()
        XCTAssertTrue(app.descendants(matching: .any)["quiz.feedbackCard"].firstMatch.waitForExistence(timeout: 5))
        nextButton.tap()

        // Verify Result screen shows 3/3 and return to list
        let resultRoot = app.descendants(matching: .any)["quiz.result.root"].firstMatch
        XCTAssertTrue(resultRoot.waitForExistence(timeout: 5), "Expected quiz result view")

        let resultScore = app.descendants(matching: .any)["quiz.result.score"].firstMatch
        XCTAssertTrue(resultScore.waitForExistence(timeout: 5), "Expected quiz result score")
        let scoreText = (resultScore.value as? String) ?? resultScore.label
        XCTAssertTrue(scoreText.contains("3/3"), "Expected result score to contain '3/3', got '\(scoreText)'")

        let backToTextsButton = app.buttons["quiz.result.backButton"].firstMatch
        XCTAssertTrue(backToTextsButton.waitForExistence(timeout: 5), "Expected Back to texts button")
        backToTextsButton.tap()

        // Back on list: tab bar is visible and Lauantai saunassa shows 3/3 score
        XCTAssertTrue(readRoot.waitForExistence(timeout: 5), "Expected to return to Read list")
        XCTAssertTrue(app.buttons["tab.read"].waitForExistence(timeout: 5), "Expected tab bar visible on Read list")

        let saunaScore = app.descendants(matching: .any)["read.card.score.sauna"].firstMatch
        XCTAssertTrue(saunaScore.waitForExistence(timeout: 5), "Expected score badge on Lauantai saunassa card")
        let cardScoreText = (saunaScore.value as? String) ?? saunaScore.label
        XCTAssertTrue(cardScoreText.contains("3/3"), "Expected card score to contain '3/3', got '\(cardScoreText)'")
    }
}
