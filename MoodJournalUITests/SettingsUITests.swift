import XCTest

final class SettingsUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        app.tabBars.buttons["tab.settings"].tap()
    }

    private func timePickerRow() -> XCUIElement {
        app.cells["settings.timePicker"]
    }

    func testTurningTheReminderOnRevealsTheTimePickerAndOffHidesIt() {
        let toggle = app.switches["settings.reminderSwitch"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        XCTAssertFalse(timePickerRow().exists)
        toggle.tap()
        XCTAssertTrue(timePickerRow().waitForExistence(timeout: 3))
        toggle.tap()
        XCTAssertTrue(timePickerRow().waitForNonExistence(timeout: 3))
    }

    func testDeleteAllAsksForConfirmationAndCancelLeavesTheScreenAsItWas() {
        let deleteRow = app.cells["settings.deleteAll"]
        XCTAssertTrue(deleteRow.waitForExistence(timeout: 5))
        deleteRow.tap()
        let alert = app.alerts["Delete all entries?"]
        XCTAssertTrue(alert.waitForExistence(timeout: 3))
        XCTAssertTrue(alert.buttons["Delete All"].exists)
        alert.buttons["Cancel"].tap()
        XCTAssertTrue(alert.waitForNonExistence(timeout: 3))
        XCTAssertTrue(deleteRow.exists)
    }
}
