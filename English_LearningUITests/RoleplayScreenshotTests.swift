import XCTest

final class RoleplayScreenshotTests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testRoleplayScreenshotsLight() throws {
        try captureAllRoleplayScreenshots(interfaceStyle: "Light", suffix: "light")
    }

    @MainActor
    func testRoleplayScreenshotsDark() throws {
        try captureAllRoleplayScreenshots(interfaceStyle: "Dark", suffix: "dark")
    }

    @MainActor
    private func captureAllRoleplayScreenshots(interfaceStyle: String, suffix: String) throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleInterfaceStyle", interfaceStyle, "-skipOnboarding"]
        app.launch()

        // 1. Path map
        let learnRoot = app.descendants(matching: .any)["root.learn"].firstMatch
        XCTAssertTrue(learnRoot.waitForExistence(timeout: 5), "Expected Learn path map")
        captureScreenshot(app: app, named: "path-map-\(suffix)")

        // 2. Popover open
        let currentNode = app.buttons["learn.node.u1-l4"].firstMatch
        XCTAssertTrue(currentNode.waitForExistence(timeout: 5), "Expected current lesson node")
        currentNode.tap()

        let startButton = app.buttons["learn.popover.start"].firstMatch
        XCTAssertTrue(startButton.waitForExistence(timeout: 5), "Expected lesson popover")
        captureScreenshot(app: app, named: "popover-open-\(suffix)")

        // Enter Lesson Player
        startButton.tap()
        let lessonRoot = app.descendants(matching: .any)["lesson.root"].firstMatch
        XCTAssertTrue(lessonRoot.waitForExistence(timeout: 5), "Expected LessonPlayerView")

        let checkButton = app.buttons["lesson.checkButton"].firstMatch
        let continueButton = app.buttons["lesson.feedback.continue"].firstMatch

        // 3. Exercise: choose_reply
        let chooseOpt1 = app.buttons["lesson.choose.option.1"].firstMatch
        XCTAssertTrue(chooseOpt1.waitForExistence(timeout: 5), "Expected choose_reply options")
        captureScreenshot(app: app, named: "exercise-choose-reply-\(suffix)")

        // 4. Feedback wrong (select wrong option 1)
        chooseOpt1.tap()
        checkButton.tap()
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5), "Expected wrong feedback sheet")
        captureScreenshot(app: app, named: "feedback-wrong-\(suffix)")
        continueButton.tap()

        // 5. Exercise: fill_blank
        let fillChip0 = app.buttons["lesson.fill.chip.0"].firstMatch
        XCTAssertTrue(fillChip0.waitForExistence(timeout: 5), "Expected fill_blank chips")
        captureScreenshot(app: app, named: "exercise-fill-blank-\(suffix)")

        // 6. Feedback correct (select correct chip 0)
        fillChip0.tap()
        checkButton.tap()
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5), "Expected correct feedback sheet")
        captureScreenshot(app: app, named: "feedback-correct-\(suffix)")
        continueButton.tap()

        // 7. Exercise: word_bank
        let firstWord = app.buttons["lesson.bank.pool.Haluaisin"].firstMatch
        XCTAssertTrue(firstWord.waitForExistence(timeout: 5), "Expected word_bank pool")
        captureScreenshot(app: app, named: "exercise-word-bank-\(suffix)")

        for word in ["Haluaisin", "myös", "korvapuustin."] {
            app.buttons["lesson.bank.pool.\(word)"].firstMatch.tap()
        }
        checkButton.tap()
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        continueButton.tap()

        // 8. Exercise: listen_choose
        let listenOpt0 = app.buttons["lesson.listen.option.0"].firstMatch
        XCTAssertTrue(listenOpt0.waitForExistence(timeout: 5), "Expected listen_choose options")
        captureScreenshot(app: app, named: "exercise-listen-choose-\(suffix)")

        listenOpt0.tap()
        checkButton.tap()
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        continueButton.tap()

        // 9. Exercise: match_pairs
        let firstLeft = app.buttons["lesson.match.left.pair-kahvi"].firstMatch
        XCTAssertTrue(firstLeft.waitForExistence(timeout: 5), "Expected match_pairs left column")
        captureScreenshot(app: app, named: "exercise-match-pairs-\(suffix)")

        for pairId in ["pair-kahvi", "pair-kauramaito", "pair-kiitos", "pair-yksi"] {
            app.buttons["lesson.match.left.\(pairId)"].firstMatch.tap()
            app.buttons["lesson.match.right.\(pairId)"].firstMatch.tap()
        }
        checkButton.tap()
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        continueButton.tap()

        // Final turn (Turn 6: choose_reply) -> Lesson complete
        let finalOpt0 = app.buttons["lesson.choose.option.0"].firstMatch
        XCTAssertTrue(finalOpt0.waitForExistence(timeout: 5))
        finalOpt0.tap()
        checkButton.tap()
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5))
        continueButton.tap()

        // 10. Lesson complete
        let completeRoot = app.descendants(matching: .any)["lessonComplete.root"].firstMatch
        XCTAssertTrue(completeRoot.waitForExistence(timeout: 5), "Expected LessonCompleteView")
        captureScreenshot(app: app, named: "lesson-complete-\(suffix)")
    }

    @MainActor
    private func captureScreenshot(app: XCUIApplication, named name: String) {
        let target: XCUIElement
        if app.sheets.firstMatch.exists {
            target = app.sheets.firstMatch
        } else {
            target = app.windows.firstMatch
            XCTAssertTrue(target.waitForExistence(timeout: 5), "Expected window for screenshot \(name)")
        }
        let attachment = XCTAttachment(screenshot: target.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
