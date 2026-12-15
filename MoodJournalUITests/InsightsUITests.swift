import XCTest

final class InsightsUITests: XCTestCase {
    private var app: XCUIApplication!
    private let timeout: TimeInterval = 5

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uiTesting", "-seedSampleData"]
        app.launch()
        app.tabBars.buttons["tab.insights"].tap()
    }

    func testShowsTheChartAndStreakAndSwitchesToThirtyDays() {
        let chart = app.images["insights.chart"]
        XCTAssertTrue(chart.waitForExistence(timeout: timeout))
        XCTAssertTrue(chart.label.contains("7 days"), chart.label)
        XCTAssertTrue(app.otherElements["insights.streak"].exists)
        XCTAssertFalse(app.otherElements["insights.empty"].exists)

        app.segmentedControls["insights.period"].buttons["30 days"].tap()

        let monthLabel = NSPredicate(format: "label CONTAINS %@", "30 days")
        expectation(for: monthLabel, evaluatedWith: chart)
        waitForExpectations(timeout: timeout)
    }
}
