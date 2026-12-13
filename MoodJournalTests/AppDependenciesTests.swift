import Combine
import XCTest
@testable import MoodJournal

final class AppDependenciesTests: XCTestCase {
    private func entries(from dependencies: AppDependencies) -> [MoodEntry] {
        var result: [MoodEntry] = []
        dependencies.repository.entriesPublisher.sink { result = $0 }.cancel()
        return result
    }

    func testNormalLaunchStartsEmpty() {
        let dependencies = AppDependencies.make(arguments: [], calendar: TestSupport.calendar, now: { TestSupport.today })
        XCTAssertTrue(entries(from: dependencies).isEmpty)
    }

    func testUITestingLaunchStartsEmpty() {
        let dependencies = AppDependencies.make(arguments: ["-uiTesting"], calendar: TestSupport.calendar,
                                                now: { TestSupport.today })
        XCTAssertTrue(entries(from: dependencies).isEmpty)
    }

    func testUITestingWithSeedFillsSampleData() {
        let dependencies = AppDependencies.make(arguments: ["-uiTesting", "-seedSampleData"],
                                                calendar: TestSupport.calendar, now: { TestSupport.today })
        XCTAssertEqual(entries(from: dependencies).count,
                       SampleData.entries(today: TestSupport.today, calendar: TestSupport.calendar).count)
    }

    func testSeedFlagAloneIsIgnoredOutsideUITesting() {
        let dependencies = AppDependencies.make(arguments: ["-seedSampleData"], calendar: TestSupport.calendar,
                                                now: { TestSupport.today })
        XCTAssertTrue(entries(from: dependencies).isEmpty)
    }

    func testClockAndCalendarAreInjected() {
        let dependencies = AppDependencies.make(arguments: [], calendar: TestSupport.calendar, now: { TestSupport.today })
        XCTAssertEqual(dependencies.now(), TestSupport.today)
        XCTAssertEqual(dependencies.calendar, TestSupport.calendar)
    }
}
