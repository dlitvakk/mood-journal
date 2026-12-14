import XCTest

final class TodayUITests: XCTestCase {
    func testTodayPreviewsMoodAndResetsAfterSavingANote() {
        continueAfterFailure = false
        let app = launchToday()
        saveTodayEntry("Morning run", in: app)

        let form = app.scrollViews["today.form"]
        let save = app.buttons["today.save"]
        reveal(save, in: form)
        XCTAssertFalse(save.isEnabled)
        XCTAssertEqual(app.staticTexts["today.noteCount"].label, "0 of 280 characters")
        XCTAssertFalse(app.descendants(matching: .any)["today.tag.sport"].isSelected)
    }

    func testSavedEntryAppearsInHistory() throws {
        continueAfterFailure = false
        let app = launchToday()
        let note = "B5 morning run"
        saveTodayEntry(note, in: app)

        let history = app.tabBars.buttons["tab.history"]
        XCTAssertTrue(history.waitForExistence(timeout: 5))
        history.tap()

        let table = app.tables["history.table"]
        let placeholder = app.staticTexts["Your past entries will live here."]
        if !table.waitForExistence(timeout: 5) {
            try XCTSkipIf(placeholder.exists, "C1 dependency: History still shows the original placeholder.")
            XCTFail("History must expose the entry list as history.table")
            return
        }

        let rows = table.cells.matching(NSPredicate(format: "identifier BEGINSWITH %@", "history.cell."))
        let noteLabel = rows.containing(NSPredicate(format: "label == %@", note)).firstMatch
        let combinedLabel = rows.matching(NSPredicate(format: "label CONTAINS %@", note)).firstMatch
        XCTAssertTrue(combinedLabel.exists || noteLabel.waitForExistence(timeout: 5) || combinedLabel.exists,
                      "The saved Today entry should appear in a History row")
    }

    private func launchToday() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
        return app
    }

    private func saveTodayEntry(_ text: String, in app: XCUIApplication) {
        let form = app.scrollViews["today.form"]
        let phrase = app.staticTexts["today.phrase"]
        let picker = app.buttons["mood.great"]
        let tag = app.descendants(matching: .any)["today.tag.sport"]
        let note = app.textViews["today.note"]
        let counter = app.staticTexts["today.noteCount"]
        let save = app.buttons["today.save"]

        XCTAssertTrue(phrase.waitForExistence(timeout: 5))
        let greeting = phrase.label
        reveal(picker, in: form)
        picker.tap()
        XCTAssertEqual(phrase.label, greeting)
        reveal(tag, in: form)
        tag.tap()
        XCTAssertTrue(tag.isSelected)
        reveal(note, in: form)
        note.tap()
        note.typeText(text)
        XCTAssertEqual(counter.label, "\(text.count) of 280 characters")
        reveal(save, in: form)
        XCTAssertTrue(save.isEnabled)
        save.tap()

        let changed = NSPredicate(format: "label != %@", greeting)
        expectation(for: changed, evaluatedWith: phrase)
        waitForExpectations(timeout: 5)
    }

    private func reveal(_ element: XCUIElement, in form: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        for _ in 0..<4 where !element.isHittable {
            form.swipeUp()
        }
        XCTAssertTrue(element.isHittable, file: file, line: line)
    }
}
