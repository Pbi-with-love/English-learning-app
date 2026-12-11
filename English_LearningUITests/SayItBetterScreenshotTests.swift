import XCTest

final class SayItBetterScreenshotTests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // MARK: - 1. Prompt Idle

    @MainActor
    func testPromptIdleLight() throws {
        capturePromptIdle(style: "Light", name: "speak-prompt-idle-light")
    }

    @MainActor
    func testPromptIdleDark() throws {
        capturePromptIdle(style: "Dark", name: "speak-prompt-idle-dark")
    }

    // MARK: - 2. Recording

    @MainActor
    func testRecordingLight() throws {
        captureRecording(style: "Light", name: "speak-recording-light")
    }

    @MainActor
    func testRecordingDark() throws {
        captureRecording(style: "Dark", name: "speak-recording-dark")
    }

    // MARK: - 3. Typing Open

    @MainActor
    func testTypingOpenLight() throws {
        captureTypingOpen(style: "Light", name: "speak-typing-open-light")
    }

    @MainActor
    func testTypingOpenDark() throws {
        captureTypingOpen(style: "Dark", name: "speak-typing-open-dark")
    }

    // MARK: - 4. Processing

    @MainActor
    func testProcessingLight() throws {
        captureProcessing(style: "Light", name: "speak-processing-light")
    }

    @MainActor
    func testProcessingDark() throws {
        captureProcessing(style: "Dark", name: "speak-processing-dark")
    }

    // MARK: - 5. Result

    @MainActor
    func testResultLight() throws {
        captureResult(style: "Light", name: "speak-result-light")
    }

    @MainActor
    func testResultDark() throws {
        captureResult(style: "Dark", name: "speak-result-dark")
    }

    // MARK: - 6. Mic Denied

    @MainActor
    func testMicDeniedLight() throws {
        captureMicDenied(style: "Light", name: "speak-mic-denied-light")
    }

    @MainActor
    func testMicDeniedDark() throws {
        captureMicDenied(style: "Dark", name: "speak-mic-denied-dark")
    }

    // MARK: - 7. Failed

    @MainActor
    func testFailedLight() throws {
        captureFailed(style: "Light", name: "speak-failed-light")
    }

    @MainActor
    func testFailedDark() throws {
        captureFailed(style: "Dark", name: "speak-failed-dark")
    }

    // MARK: - Helpers

    @MainActor
    private func launchSpeak(style: String, extraArgs: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleInterfaceStyle", style, "-skipOnboarding"] + extraArgs
        app.launch()

        let speakTab = app.buttons["tab.speak"].firstMatch
        XCTAssertTrue(speakTab.waitForExistence(timeout: 5), "Expected tab.speak button")
        speakTab.tap()

        let speakRoot = app.descendants(matching: .any)["root.speak"].firstMatch
        XCTAssertTrue(speakRoot.waitForExistence(timeout: 5), "Expected root.speak view")
        return app
    }

    @MainActor
    private func capturePromptIdle(style: String, name: String) {
        let app = launchSpeak(style: style)
        XCTAssertTrue(app.buttons["speak.record"].firstMatch.waitForExistence(timeout: 5))
        captureWindowScreenshot(app: app, named: name)
    }

    @MainActor
    private func captureRecording(style: String, name: String) {
        let app = launchSpeak(style: style)
        let recordButton = app.buttons["speak.record"].firstMatch
        XCTAssertTrue(recordButton.waitForExistence(timeout: 5))
        recordButton.tap()
        XCTAssertTrue(app.staticTexts["speak.timer"].firstMatch.waitForExistence(timeout: 5))
        captureWindowScreenshot(app: app, named: name)
    }

    @MainActor
    private func captureTypingOpen(style: String, name: String) {
        let app = launchSpeak(style: style)
        let toggleTyping = app.buttons["speak.toggleTyping"].firstMatch
        XCTAssertTrue(toggleTyping.waitForExistence(timeout: 5))
        toggleTyping.tap()
        XCTAssertTrue(app.descendants(matching: .any)["speak.typingInput"].firstMatch.waitForExistence(timeout: 5))
        captureWindowScreenshot(app: app, named: name)
    }

    @MainActor
    private func captureProcessing(style: String, name: String) {
        let app = launchSpeak(style: style, extraArgs: ["-demoHoldProcessing"])
        let toggleTyping = app.buttons["speak.toggleTyping"].firstMatch
        XCTAssertTrue(toggleTyping.waitForExistence(timeout: 5))
        toggleTyping.tap()

        let input = app.descendants(matching: .any)["speak.typingInput"].firstMatch
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        input.click()
        input.typeText("Eilen minä menen kahvilaan.")

        let getFeedback = app.buttons["speak.getFeedback"].firstMatch
        XCTAssertTrue(getFeedback.waitForExistence(timeout: 5))
        getFeedback.tap()

        let processingRoot = app.descendants(matching: .any)["speak.processing"].firstMatch
        XCTAssertTrue(processingRoot.waitForExistence(timeout: 5))
        captureWindowScreenshot(app: app, named: name)
    }

    @MainActor
    private func captureResult(style: String, name: String) {
        let app = launchSpeak(style: style, extraArgs: ["-fastDemo"])
        let toggleTyping = app.buttons["speak.toggleTyping"].firstMatch
        XCTAssertTrue(toggleTyping.waitForExistence(timeout: 5))
        toggleTyping.tap()

        let input = app.descendants(matching: .any)["speak.typingInput"].firstMatch
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        input.click()
        input.typeText("Eilen minä menen kahvilaan ja ostan yksi kahvi.")

        let getFeedback = app.buttons["speak.getFeedback"].firstMatch
        XCTAssertTrue(getFeedback.waitForExistence(timeout: 5))
        getFeedback.tap()

        let resultRoot = app.descendants(matching: .any)["speak.result"].firstMatch
        XCTAssertTrue(resultRoot.waitForExistence(timeout: 8))
        captureWindowScreenshot(app: app, named: name)
    }

    @MainActor
    private func captureMicDenied(style: String, name: String) {
        let app = launchSpeak(style: style, extraArgs: ["-demoMicDenied"])
        let micDenied = app.descendants(matching: .any)["speak.micDenied"].firstMatch
        XCTAssertTrue(micDenied.waitForExistence(timeout: 5))
        captureWindowScreenshot(app: app, named: name)
    }

    @MainActor
    private func captureFailed(style: String, name: String) {
        let app = launchSpeak(style: style, extraArgs: ["-fastDemo", "-demoFail"])
        let toggleTyping = app.buttons["speak.toggleTyping"].firstMatch
        XCTAssertTrue(toggleTyping.waitForExistence(timeout: 5))
        toggleTyping.tap()

        let input = app.descendants(matching: .any)["speak.typingInput"].firstMatch
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        input.click()
        input.typeText("Eilen minä menen kahvilaan.")

        let getFeedback = app.buttons["speak.getFeedback"].firstMatch
        XCTAssertTrue(getFeedback.waitForExistence(timeout: 5))
        getFeedback.tap()

        let failedRoot = app.descendants(matching: .any)["speak.failed"].firstMatch
        XCTAssertTrue(failedRoot.waitForExistence(timeout: 8))
        captureWindowScreenshot(app: app, named: name)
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
