import XCTest

final class HistoryUITests: XCTestCase {
    func testSearchEditSaveAndDeleteEntry() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-seedSampleData"]
        app.launch()
        app.tabBars.buttons["tab.history"].tap()

        let searchField = app.searchFields["Search notes"]
        XCTAssertTrue(searchField.waitForExistence(timeout: 5))
        searchField.tap()
        searchField.typeText("personal best")

        let cell = app.cells.matching(NSPredicate(format: "identifier BEGINSWITH %@", "history.cell.")).firstMatch
        XCTAssertTrue(cell.waitForExistence(timeout: 5))
        cell.tap()

        let newMood = app.buttons["mood.awful"]
        XCTAssertTrue(newMood.waitForExistence(timeout: 5))
        newMood.tap()
        let save = app.buttons["detail.save"]
        XCTAssertTrue(save.isEnabled)
        save.tap()

        let editedCell = app.cells.matching(NSPredicate(format: "identifier BEGINSWITH %@", "history.cell.")).firstMatch
        XCTAssertTrue(editedCell.waitForExistence(timeout: 5))
        XCTAssertTrue(editedCell.label.localizedCaseInsensitiveContains("awful"))

        editedCell.swipeLeft()
        let delete = app.buttons["Delete"]
        XCTAssertTrue(delete.waitForExistence(timeout: 3))
        delete.tap()
        XCTAssertFalse(editedCell.waitForExistence(timeout: 3))
    }
}
