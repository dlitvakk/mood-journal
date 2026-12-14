import Combine
import XCTest
@testable import MoodJournal

final class SettingsViewControllerTests: XCTestCase {
    private var window: UIWindow?

    private struct Fixture {
        let sut: SettingsViewController
        let store: InMemorySettingsStore
        let scheduler: FakeNotificationScheduler
        let repository: SpyMoodRepository
        let openedURLs: () -> [URL]
    }

    private func makeFixture(reminder: ReminderSettings = .default, attachToWindow: Bool = false) -> Fixture {
        let store = InMemorySettingsStore(reminder: reminder)
        let scheduler = FakeNotificationScheduler()
        let repository = SpyMoodRepository()
        var opened: [URL] = []
        let viewModel = SettingsViewModel(store: store, scheduler: scheduler, repository: repository)
        let sut = SettingsViewController(viewModel: viewModel, openURL: { opened.append($0) })
        if !attachToWindow {
            trackForMemoryLeaks(sut)
            trackForMemoryLeaks(viewModel)
        }
        if attachToWindow {
            let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
            window.rootViewController = sut
            window.makeKeyAndVisible()
            self.window = window
            addTeardownBlock { [weak self] in
                self?.window?.isHidden = true
                self?.window?.rootViewController = nil
                self?.window = nil
            }
        }
        sut.loadViewIfNeeded()
        sut.view.layoutIfNeeded()
        return Fixture(sut: sut, store: store, scheduler: scheduler, repository: repository, openedURLs: { opened })
    }

    private func cell(_ sut: SettingsViewController, _ section: Int, _ row: Int) -> UITableViewCell {
        sut.tableView.dataSource!.tableView(sut.tableView, cellForRowAt: IndexPath(row: row, section: section))
    }

    private func control<T: UIView>(_ type: T.Type, id: String, in sut: SettingsViewController) -> T? {
        func search(_ view: UIView) -> T? {
            if let match = view as? T, view.accessibilityIdentifier == id { return match }
            return view.subviews.lazy.compactMap(search).first
        }
        let rows = sut.tableView.numberOfRows(inSection: 0)
        for row in 0..<rows {
            let cell = cell(sut, 0, row)
            if let found = cell.accessoryView.flatMap(search) ?? search(cell.contentView) { return found }
        }
        return nil
    }

    private func reminderSwitch(_ sut: SettingsViewController) -> UISwitch? {
        control(UISwitch.self, id: "settings.reminderSwitch", in: sut)
    }

    private func timePicker(_ sut: SettingsViewController) -> UIDatePicker? {
        control(UIDatePicker.self, id: "settings.timePicker", in: sut)
    }

    private func toggle(_ sut: SettingsViewController, to isOn: Bool) {
        let toggle = reminderSwitch(sut)!
        toggle.isOn = isOn
        toggle.sendActions(for: .valueChanged)
    }

    private func presentedAlert(_ sut: SettingsViewController) -> UIAlertController? {
        sut.presentedViewController as? UIAlertController
    }

    private func tap(_ title: String, in alert: UIAlertController) {
        let action = alert.actions.first { $0.title == title }!
        typealias Handler = @convention(block) (UIAlertAction) -> Void
        guard let handler = action.value(forKey: "handler") as AnyObject? else { return }
        unsafeBitCast(handler, to: Handler.self)(action)
    }

    private func components(of picker: UIDatePicker) -> DateComponents {
        Calendar.current.dateComponents([.hour, .minute], from: picker.date)
    }

    func testReminderOffShowsOnlyTheSwitchRowAndNoPicker() {
        let fixture = makeFixture()
        XCTAssertEqual(fixture.sut.tableView.numberOfRows(inSection: 0), 1)
        XCTAssertEqual(reminderSwitch(fixture.sut)?.isOn, false)
        XCTAssertNil(timePicker(fixture.sut))
    }

    func testReminderOnShowsTheSwitchOnAndThePickerAtTheSavedTime() {
        let fixture = makeFixture(reminder: ReminderSettings(isEnabled: true, time: ReminderTime(hour: 7, minute: 30)))
        XCTAssertEqual(fixture.sut.tableView.numberOfRows(inSection: 0), 2)
        XCTAssertEqual(reminderSwitch(fixture.sut)?.isOn, true)
        let picker = timePicker(fixture.sut)!
        XCTAssertEqual(picker.datePickerMode, .time)
        XCTAssertEqual(picker.preferredDatePickerStyle, .compact)
        XCTAssertEqual(components(of: picker).hour, 7)
        XCTAssertEqual(components(of: picker).minute, 30)
    }

    func testControlsAndDeleteRowHaveAccessibilityIdentifiersAndLabels() {
        let fixture = makeFixture(reminder: ReminderSettings(isEnabled: true, time: .evening))
        XCTAssertEqual(reminderSwitch(fixture.sut)?.accessibilityLabel, "Daily reminder")
        XCTAssertEqual(timePicker(fixture.sut)?.accessibilityLabel, "Reminder time")
        XCTAssertEqual(cell(fixture.sut, 0, 1).accessibilityIdentifier, "settings.timePicker")
        XCTAssertEqual(cell(fixture.sut, 1, 0).accessibilityIdentifier, "settings.deleteAll")
        XCTAssertTrue(cell(fixture.sut, 1, 0).accessibilityTraits.contains(.button))
    }

    func testTurningTheSwitchOnWithPermissionRevealsThePickerAndSchedules() {
        let fixture = makeFixture()
        toggle(fixture.sut, to: true)
        XCTAssertEqual(fixture.sut.tableView.numberOfRows(inSection: 0), 2)
        XCTAssertNotNil(timePicker(fixture.sut))
        XCTAssertEqual(fixture.scheduler.scheduled, [.evening])
    }

    func testTurningTheSwitchOffHidesThePickerAndCancels() {
        let fixture = makeFixture(reminder: ReminderSettings(isEnabled: true, time: .evening))
        toggle(fixture.sut, to: false)
        XCTAssertEqual(fixture.sut.tableView.numberOfRows(inSection: 0), 1)
        XCTAssertEqual(fixture.scheduler.cancelCount, 1)
    }

    func testDeniedPermissionResetsTheSwitchAndExplainsWithAnAlert() {
        let fixture = makeFixture(attachToWindow: true)
        fixture.scheduler.grants = false
        toggle(fixture.sut, to: true)
        XCTAssertEqual(reminderSwitch(fixture.sut)?.isOn, false)
        XCTAssertEqual(fixture.sut.tableView.numberOfRows(inSection: 0), 1)
        let alert = presentedAlert(fixture.sut)
        XCTAssertEqual(alert?.title, "Notifications are off")
        XCTAssertEqual(alert?.actions.map(\.title), ["Cancel", "Open Settings"])
        XCTAssertEqual(alert?.actions.first?.style, .cancel)
    }

    func testOpenSettingsButtonOpensTheSystemSettingsURL() {
        let fixture = makeFixture(attachToWindow: true)
        fixture.scheduler.grants = false
        toggle(fixture.sut, to: true)
        tap("Open Settings", in: presentedAlert(fixture.sut)!)
        XCTAssertEqual(fixture.openedURLs().map(\.absoluteString), [UIApplication.openSettingsURLString])
    }

    func testChangingThePickerSavesTheNewTime() {
        let fixture = makeFixture(reminder: ReminderSettings(isEnabled: true, time: .evening))
        let picker = timePicker(fixture.sut)!
        picker.date = Calendar.current.date(bySettingHour: 6, minute: 45, second: 0, of: Date())!
        picker.sendActions(for: .valueChanged)
        XCTAssertEqual(fixture.store.reminder.time, ReminderTime(hour: 6, minute: 45))
        XCTAssertEqual(fixture.scheduler.scheduled, [ReminderTime(hour: 6, minute: 45)])
    }

    func testDeleteRowAsksForConfirmationBeforeDeleting() {
        let fixture = makeFixture(attachToWindow: true)
        fixture.sut.tableView.delegate?.tableView?(fixture.sut.tableView, didSelectRowAt: IndexPath(row: 0, section: 1))
        let alert = presentedAlert(fixture.sut)
        XCTAssertEqual(alert?.title, "Delete all entries?")
        XCTAssertEqual(alert?.message, "Every entry on this device will be removed. This cannot be undone.")
        XCTAssertEqual(alert?.actions.map(\.title), ["Cancel", "Delete All"])
        XCTAssertEqual(alert?.actions.map(\.style), [.cancel, .destructive])
        XCTAssertEqual(fixture.repository.deleteAllCount, 0)
    }

    func testConfirmingDeletesAllEntriesOnce() {
        let fixture = makeFixture(attachToWindow: true)
        fixture.sut.tableView.delegate?.tableView?(fixture.sut.tableView, didSelectRowAt: IndexPath(row: 0, section: 1))
        tap("Delete All", in: presentedAlert(fixture.sut)!)
        XCTAssertEqual(fixture.repository.deleteAllCount, 1)
    }

    func testCancellingDeletesNothing() {
        let fixture = makeFixture(attachToWindow: true)
        fixture.sut.tableView.delegate?.tableView?(fixture.sut.tableView, didSelectRowAt: IndexPath(row: 0, section: 1))
        tap("Cancel", in: presentedAlert(fixture.sut)!)
        XCTAssertEqual(fixture.repository.deleteAllCount, 0)
    }

    func testIsReleasedWithItsViewModel() {
        _ = makeFixture(reminder: ReminderSettings(isEnabled: true, time: .evening))
    }

    func testTitleIsSettings() {
        XCTAssertEqual(makeFixture().sut.title, "Settings")
    }

    func testControlRowsPlaceTheControlBesideTheTitleAndStackItAtAccessibilitySizes() {
        let control = UISwitch()
        let sut = SettingsRowCell(title: "Daily reminder", control: control)
        trackForMemoryLeaks(sut)
        sut.apply(UITraitCollection(preferredContentSizeCategory: .large))
        XCTAssertEqual(sut.stackAxis, .horizontal)
        sut.apply(UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraExtraLarge))
        XCTAssertEqual(sut.stackAxis, .vertical)
        sut.apply(UITraitCollection(preferredContentSizeCategory: .medium))
        XCTAssertEqual(sut.stackAxis, .horizontal)
    }

    func testTitleOfAControlRowWrapsInsteadOfTruncating() {
        let sut = SettingsRowCell(title: "Daily reminder", control: UISwitch())
        XCTAssertEqual(sut.titleLabel.numberOfLines, 0)
        XCTAssertTrue(sut.titleLabel.adjustsFontForContentSizeCategory)
    }

    func testScreenUsesTheAppPalette() {
        let fixture = makeFixture(reminder: ReminderSettings(isEnabled: true, time: .evening))
        XCTAssertEqual(fixture.sut.tableView.backgroundColor, Theme.background)
        let rowCell = cell(fixture.sut, 0, 0) as? SettingsRowCell
        XCTAssertEqual(rowCell?.backgroundColor, Theme.card)
        XCTAssertEqual(rowCell?.titleLabel.textColor, Theme.textPrimary)
        XCTAssertEqual(reminderSwitch(fixture.sut)?.onTintColor, Theme.accent)
        let deleteCell = cell(fixture.sut, 1, 0)
        XCTAssertEqual(deleteCell.backgroundColor, Theme.card)
        XCTAssertEqual((deleteCell.contentConfiguration as? UIListContentConfiguration)?.textProperties.color, Theme.destructive)
    }

    func testFooterUsesTheSecondaryTextColor() {
        let fixture = makeFixture()
        let footer = UITableViewHeaderFooterView()
        footer.textLabel?.text = "Removes every mood entry from this device."
        fixture.sut.tableView.delegate?.tableView?(fixture.sut.tableView, willDisplayFooterView: footer, forSection: 1)
        XCTAssertEqual(footer.textLabel?.textColor, Theme.textSecondary)
    }
}
