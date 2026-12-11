import XCTest

final class SayItBetterUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testVoiceRecordStopResultAndTryAnotherQuestion() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-skipOnboarding", "-fastDemo"]
        app.launch()

        openSpeakTab(app)

        let promptLabel = app.staticTexts["speak.promptTarget"].firstMatch
        XCTAssertTrue(promptLabel.waitForExistence(timeout: 5), "Expected prompt target text")
        let initialPrompt = promptLabel.label

        let recordButton = app.buttons["speak.record"].firstMatch
        XCTAssertTrue(recordButton.waitForExistence(timeout: 5), "Expected speak.record button")
        recordButton.tap()

        // Wait until stop becomes enabled after the 3-second minimum (sped up by -fastDemo)
        let stopEnabled = NSPredicate(format: "isEnabled == true")
        let enabledExpectation = XCTNSPredicateExpectation(predicate: stopEnabled, object: recordButton)
        let waitResult = XCTWaiter.wait(for: [enabledExpectation], timeout: 6)
        XCTAssertEqual(waitResult, .completed, "Expected stop button to become enabled after minimum recording time")
        recordButton.tap()

        // Result screen shows 3 corrections
        let resultRoot = app.descendants(matching: .any)["speak.result"].firstMatch
        XCTAssertTrue(resultRoot.waitForExistence(timeout: 8), "Expected result screen after stopping recording")

        for index in 0..<3 {
            let correction = app.descendants(matching: .any)["speak.correction.\(index)"].firstMatch
            XCTAssertTrue(correction.waitForExistence(timeout: 5), "Expected correction row \(index)")
        }

        // Try another question returns to prompt with a different question
        let tryAnother = app.buttons["speak.tryAnother"].firstMatch
        XCTAssertTrue(tryAnother.waitForExistence(timeout: 5), "Expected Try another question button")
        tryAnother.tap()

        XCTAssertTrue(promptLabel.waitForExistence(timeout: 5), "Expected prompt screen after Try another question")
        XCTAssertNotEqual(promptLabel.label, initialPrompt, "Expected a new prompt after Try another question")
    }

    @MainActor
    func testTypedPathShowsResultAndReturnsDone() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-skipOnboarding", "-fastDemo"]
        app.launch()

        openSpeakTab(app)

        let toggleTyping = app.buttons["speak.toggleTyping"].firstMatch
        XCTAssertTrue(toggleTyping.waitForExistence(timeout: 5), "Expected Prefer typing? button")
        toggleTyping.tap()

        let getFeedback = app.buttons["speak.getFeedback"].firstMatch
        XCTAssertTrue(getFeedback.waitForExistence(timeout: 5), "Expected Get feedback button")
        XCTAssertFalse(getFeedback.isEnabled, "Expected Get feedback to be disabled while input is empty")

        let typingInput = app.descendants(matching: .any)["speak.typingInput"].firstMatch
        XCTAssertTrue(typingInput.waitForExistence(timeout: 5), "Expected typing input")
        typingInput.click()
        typingInput.typeText("Eilen minä menen kahvilaan ja ostan yksi kahvi.")

        XCTAssertTrue(getFeedback.isEnabled, "Expected Get feedback to be enabled once text is entered")
        getFeedback.tap()

        let resultRoot = app.descendants(matching: .any)["speak.result"].firstMatch
        XCTAssertTrue(resultRoot.waitForExistence(timeout: 8), "Expected result screen after typed submission")

        for index in 0..<3 {
            let correction = app.descendants(matching: .any)["speak.correction.\(index)"].firstMatch
            XCTAssertTrue(correction.waitForExistence(timeout: 5), "Expected correction row \(index)")
        }

        let doneButton = app.buttons["speak.done"].firstMatch
        XCTAssertTrue(doneButton.waitForExistence(timeout: 5), "Expected Done button")
        doneButton.tap()

        let speakRoot = app.descendants(matching: .any)["root.speak"].firstMatch
        XCTAssertTrue(speakRoot.waitForExistence(timeout: 5), "Expected Speak prompt root after Done")
    }

    @MainActor
    func testDemoMicDeniedShowsTypeInsteadAndOpensTyping() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-skipOnboarding", "-demoMicDenied"]
        app.launch()

        openSpeakTab(app)

        let micDenied = app.descendants(matching: .any)["speak.micDenied"].firstMatch
        XCTAssertTrue(micDenied.waitForExistence(timeout: 5), "Expected mic permission denied view")

        let typeInstead = app.buttons["speak.typeInstead"].firstMatch
        XCTAssertTrue(typeInstead.waitForExistence(timeout: 5), "Expected Type instead button")
        typeInstead.tap()

        let typingInput = app.descendants(matching: .any)["speak.typingInput"].firstMatch
        XCTAssertTrue(typingInput.waitForExistence(timeout: 5), "Expected typing input after tapping Type instead")
    }

    @MainActor
    private func openSpeakTab(_ app: XCUIApplication) {
        let speakTab = app.buttons["tab.speak"].firstMatch
        XCTAssertTrue(speakTab.waitForExistence(timeout: 5), "Expected tab.speak button")
        speakTab.tap()
        let speakRoot = app.descendants(matching: .any)["root.speak"].firstMatch
        XCTAssertTrue(speakRoot.waitForExistence(timeout: 5), "Expected root.speak view")
    }
}
