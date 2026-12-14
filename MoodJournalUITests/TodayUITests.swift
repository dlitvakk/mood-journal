import XCTest

final class TodayUITests: XCTestCase {
    func testTodayPreviewsMoodAndResetsAfterSavingANote() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()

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
        note.typeText("Morning run")
        XCTAssertEqual(counter.label, "11 of 280 characters")
        reveal(save, in: form)
        XCTAssertTrue(save.isEnabled)
        save.tap()

        let changed = NSPredicate(format: "label != %@", greeting)
        expectation(for: changed, evaluatedWith: phrase)
        waitForExpectations(timeout: 5)
        reveal(save, in: form)
        XCTAssertFalse(save.isEnabled)
        XCTAssertEqual(counter.label, "0 of 280 characters")
        XCTAssertFalse(tag.isSelected)
    }

    private func reveal(_ element: XCUIElement, in form: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        for _ in 0..<4 where !element.isHittable {
            form.swipeUp()
        }
        XCTAssertTrue(element.isHittable, file: file, line: line)
    }
}
