import XCTest

final class ShellScreenshotTests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testShellLight() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleInterfaceStyle", "Light", "-skipOnboarding"]
        app.launch()

        let learnRoot = app.descendants(matching: .any)["root.learn"].firstMatch
        XCTAssertTrue(learnRoot.waitForExistence(timeout: 5), "Expected Learn placeholder root in light mode")

        captureWindowScreenshot(app: app, named: "shell-light")
    }

    @MainActor
    func testShellDark() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-AppleInterfaceStyle", "Dark", "-skipOnboarding"]
        app.launch()

        let learnRoot = app.descendants(matching: .any)["root.learn"].firstMatch
        XCTAssertTrue(learnRoot.waitForExistence(timeout: 5), "Expected Learn placeholder root in dark mode")

        captureWindowScreenshot(app: app, named: "shell-dark")
    }

    @MainActor
    func testGalleryLight() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-skipOnboarding", "-componentGallery", "-AppleInterfaceStyle", "Light"]
        app.launch()

        let galleryRoot = app.descendants(matching: .any)["gallery.root"].firstMatch
        XCTAssertTrue(galleryRoot.waitForExistence(timeout: 5), "Expected component gallery root in light mode")

        captureWindowScreenshot(app: app, named: "gallery-light")
    }

    @MainActor
    func testGalleryDark() throws {
        let app = XCUIApplication()
        app.launchArguments += ["-skipOnboarding", "-componentGallery", "-AppleInterfaceStyle", "Dark"]
        app.launch()

        let galleryRoot = app.descendants(matching: .any)["gallery.root"].firstMatch
        XCTAssertTrue(galleryRoot.waitForExistence(timeout: 5), "Expected component gallery root in dark mode")

        captureWindowScreenshot(app: app, named: "gallery-dark")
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
