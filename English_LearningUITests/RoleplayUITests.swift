import XCTest

final class RoleplayUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testCompleteRoleplayLessonFlowAndReturnToPath() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-skipOnboarding"]
        app.launch()

        // 1. Land on Learn path map
        let learnRoot = app.descendants(matching: .any)["root.learn"].firstMatch
        XCTAssertTrue(learnRoot.waitForExistence(timeout: 5), "Expected Learn path map root")

        // 2. Tap current node (Lesson 4: Buying coffee)
        let currentNode = app.buttons["learn.node.u1-l4"].firstMatch
        XCTAssertTrue(currentNode.waitForExistence(timeout: 5), "Expected current lesson node u1-l4")
        currentNode.tap()

        // 3. Popover opens -> tap Start lesson
        let startButton = app.buttons["learn.popover.start"].firstMatch
        XCTAssertTrue(startButton.waitForExistence(timeout: 5), "Expected Start lesson CTA in popover")
        startButton.tap()

        // 4. Lesson player opens
        let lessonRoot = app.descendants(matching: .any)["lesson.root"].firstMatch
        XCTAssertTrue(lessonRoot.waitForExistence(timeout: 5), "Expected LessonPlayerView root")

        let checkButton = app.buttons["lesson.checkButton"].firstMatch
        let continueButton = app.buttons["lesson.feedback.continue"].firstMatch

        // Turn 1: choose_reply
        let chooseOpt0 = app.buttons["lesson.choose.option.0"].firstMatch
        XCTAssertTrue(chooseOpt0.waitForExistence(timeout: 5), "Expected choose_reply option 0")
        chooseOpt0.tap()
        checkButton.tap()
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5), "Expected feedback Continue button")
        continueButton.tap()

        // Turn 2: fill_blank
        let fillChip0 = app.buttons["lesson.fill.chip.0"].firstMatch
        XCTAssertTrue(fillChip0.waitForExistence(timeout: 5), "Expected fill_blank chip 0")
        fillChip0.tap()
        checkButton.tap()
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5), "Expected feedback Continue button")
        continueButton.tap()

        // Turn 3: word_bank
        for word in ["Haluaisin", "myös", "korvapuustin."] {
            let chip = app.buttons["lesson.bank.pool.\(word)"].firstMatch
            XCTAssertTrue(chip.waitForExistence(timeout: 5), "Expected word_bank pool chip \(word)")
            chip.tap()
        }
        checkButton.tap()
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5), "Expected feedback Continue button")
        continueButton.tap()

        // Turn 4: listen_choose
        let listenOpt0 = app.buttons["lesson.listen.option.0"].firstMatch
        XCTAssertTrue(listenOpt0.waitForExistence(timeout: 5), "Expected listen_choose option 0")
        listenOpt0.tap()
        checkButton.tap()
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5), "Expected feedback Continue button")
        continueButton.tap()

        // Turn 5: match_pairs
        for pairId in ["pair-kahvi", "pair-kauramaito", "pair-kiitos", "pair-yksi"] {
            let left = app.buttons["lesson.match.left.\(pairId)"].firstMatch
            let right = app.buttons["lesson.match.right.\(pairId)"].firstMatch
            XCTAssertTrue(left.waitForExistence(timeout: 5), "Expected match left \(pairId)")
            left.tap()
            XCTAssertTrue(right.waitForExistence(timeout: 5), "Expected match right \(pairId)")
            right.tap()
        }
        checkButton.tap()
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5), "Expected feedback Continue button")
        continueButton.tap()

        // Turn 6: choose_reply
        let finalOpt0 = app.buttons["lesson.choose.option.0"].firstMatch
        XCTAssertTrue(finalOpt0.waitForExistence(timeout: 5), "Expected final choose_reply option 0")
        finalOpt0.tap()
        checkButton.tap()
        XCTAssertTrue(continueButton.waitForExistence(timeout: 5), "Expected feedback Continue button")
        continueButton.tap()

        // 5. Lesson complete screen
        let completeRoot = app.descendants(matching: .any)["lessonComplete.root"].firstMatch
        XCTAssertTrue(completeRoot.waitForExistence(timeout: 5), "Expected LessonCompleteView root")

        let finishButton = app.buttons["lessonComplete.continue"].firstMatch
        XCTAssertTrue(finishButton.waitForExistence(timeout: 5), "Expected Continue button on Lesson complete")
        finishButton.tap()

        // 6. Back on path map
        XCTAssertTrue(learnRoot.waitForExistence(timeout: 5), "Expected to return to Learn path map")
    }
}
