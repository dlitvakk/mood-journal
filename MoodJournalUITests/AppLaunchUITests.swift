import XCTest

final class AppLaunchUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
    }

    func testShowsFourTabs() {
        for id in ["tab.today", "tab.history", "tab.insights", "tab.settings"] {
            XCTAssertTrue(app.tabBars.buttons[id].waitForExistence(timeout: 5), "Missing tab \(id)")
        }
    }

    func testCanSwitchBetweenTabs() {
        let titles = [("tab.history", "History"), ("tab.insights", "Insights"),
                      ("tab.settings", "Settings"), ("tab.today", "Today")]
        for (id, title) in titles {
            app.tabBars.buttons[id].tap()
            XCTAssertTrue(app.navigationBars[title].waitForExistence(timeout: 3), "No \(title) screen")
        }
    }
}
