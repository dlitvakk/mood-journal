import XCTest
@testable import MoodJournal

final class SettingsStoreTests: XCTestCase {
    private var suiteName: String!
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "test.settings.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
        super.tearDown()
    }

    private func makeDefaultsStore() -> UserDefaultsSettingsStore {
        let sut = UserDefaultsSettingsStore(defaults: defaults)
        trackForMemoryLeaks(sut)
        return sut
    }

    func testFreshStoreHasTheReminderOffAtEightInTheEvening() {
        XCTAssertEqual(makeDefaultsStore().reminder, ReminderSettings(isEnabled: false, time: ReminderTime(hour: 20, minute: 0)))
        XCTAssertEqual(InMemorySettingsStore().reminder, ReminderSettings(isEnabled: false, time: ReminderTime(hour: 20, minute: 0)))
    }

    func testSavedReminderSurvivesANewStoreOnTheSameDefaults() {
        makeDefaultsStore().reminder = ReminderSettings(isEnabled: true, time: ReminderTime(hour: 7, minute: 30))
        XCTAssertEqual(makeDefaultsStore().reminder, ReminderSettings(isEnabled: true, time: ReminderTime(hour: 7, minute: 30)))
    }

    func testSwitchingOffKeepsTheChosenTime() {
        let sut = makeDefaultsStore()
        sut.reminder = ReminderSettings(isEnabled: true, time: ReminderTime(hour: 6, minute: 45))
        sut.reminder.isEnabled = false
        XCTAssertEqual(makeDefaultsStore().reminder, ReminderSettings(isEnabled: false, time: ReminderTime(hour: 6, minute: 45)))
    }

    func testStoresDoNotShareStateThroughOtherDefaults() {
        makeDefaultsStore().reminder = ReminderSettings(isEnabled: true, time: ReminderTime(hour: 9, minute: 5))
        let other = UserDefaults(suiteName: "test.settings.other.\(UUID().uuidString)")!
        XCTAssertFalse(UserDefaultsSettingsStore(defaults: other).reminder.isEnabled)
    }

    func testOutOfRangeSavedTimeFallsBackToTheDefault() {
        defaults.set(99, forKey: "reminder.hour")
        defaults.set(-4, forKey: "reminder.minute")
        XCTAssertEqual(makeDefaultsStore().reminder.time, ReminderTime(hour: 20, minute: 0))
    }

    func testInMemoryStoreKeepsWhatWasSet() {
        let sut = InMemorySettingsStore()
        trackForMemoryLeaks(sut)
        sut.reminder = ReminderSettings(isEnabled: true, time: ReminderTime(hour: 8, minute: 15))
        XCTAssertEqual(sut.reminder, ReminderSettings(isEnabled: true, time: ReminderTime(hour: 8, minute: 15)))
    }
}
