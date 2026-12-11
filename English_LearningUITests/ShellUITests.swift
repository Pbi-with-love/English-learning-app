import XCTest

final class ShellUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAppLaunchesIntoLearnTabAndSwitchesAllTabs() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-skipOnboarding"]
        app.launch()

        // App launches into the Learn tab
        let learnRoot = app.descendants(matching: .any)["root.learn"].firstMatch
        XCTAssertTrue(learnRoot.waitForExistence(timeout: 5), "Expected Learn placeholder root on launch")

        // Tap Cards tab
        let cardsTab = app.buttons["tab.cards"].firstMatch
        XCTAssertTrue(cardsTab.waitForExistence(timeout: 5), "Expected tab.cards button")
        cardsTab.tap()
        XCTAssertTrue(app.descendants(matching: .any)["root.cards"].firstMatch.waitForExistence(timeout: 5), "Expected Cards placeholder root")

        // Tap Read tab
        let readTab = app.buttons["tab.read"].firstMatch
        XCTAssertTrue(readTab.waitForExistence(timeout: 5), "Expected tab.read button")
        readTab.tap()
        XCTAssertTrue(app.descendants(matching: .any)["root.read"].firstMatch.waitForExistence(timeout: 5), "Expected Read placeholder root")

        // Tap Speak tab
        let speakTab = app.buttons["tab.speak"].firstMatch
        XCTAssertTrue(speakTab.waitForExistence(timeout: 5), "Expected tab.speak button")
        speakTab.tap()
        XCTAssertTrue(app.descendants(matching: .any)["root.speak"].firstMatch.waitForExistence(timeout: 5), "Expected Speak placeholder root")

        // Tap Learn tab again
        let learnTab = app.buttons["tab.learn"].firstMatch
        XCTAssertTrue(learnTab.waitForExistence(timeout: 5), "Expected tab.learn button")
        learnTab.tap()
        XCTAssertTrue(app.descendants(matching: .any)["root.learn"].firstMatch.waitForExistence(timeout: 5), "Expected Learn placeholder root after returning")
    }
}
