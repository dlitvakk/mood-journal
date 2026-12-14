import Combine
import UIKit

final class SettingsViewController: UITableViewController {
    private enum Section: Int, CaseIterable {
        case reminder
        case data
    }

    private let viewModel: SettingsViewModel
    private let calendar: Calendar
    private let openURL: (URL) -> Void
    private let reminderSwitch = UISwitch()
    private let timePicker = UIDatePicker()
    private var cancellables = Set<AnyCancellable>()
    private var displayedReminderRows = 1

    init(viewModel: SettingsViewModel, calendar: Calendar = .current, openURL: @escaping (URL) -> Void = { UIApplication.shared.open($0) }) {
        self.viewModel = viewModel
        self.calendar = calendar
        self.openURL = openURL
        super.init(style: .insetGrouped)
        title = "Settings"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.backgroundColor = Theme.background
        tableView.cellLayoutMarginsFollowReadableWidth = true
        configureControls()
        viewModel.statePublisher
            .sink { [weak self] in self?.apply($0) }
            .store(in: &cancellables)
        viewModel.eventsPublisher
            .sink { [weak self] event in
                switch event {
                case .permissionDenied: self?.presentPermissionDeniedAlert()
                }
            }
            .store(in: &cancellables)
    }

    private func configureControls() {
        reminderSwitch.accessibilityIdentifier = "settings.reminderSwitch"
        reminderSwitch.accessibilityLabel = "Daily reminder"
        reminderSwitch.onTintColor = Theme.accent
        reminderSwitch.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            viewModel.setReminder(enabled: reminderSwitch.isOn)
        }, for: .valueChanged)

        timePicker.datePickerMode = .time
        timePicker.preferredDatePickerStyle = .compact
        timePicker.accessibilityIdentifier = "settings.timePicker"
        timePicker.accessibilityLabel = "Reminder time"
        timePicker.addAction(UIAction { [weak self] _ in
            guard let self else { return }
            let parts = calendar.dateComponents([.hour, .minute], from: timePicker.date)
            viewModel.setReminderTime(ReminderTime(hour: parts.hour ?? 0, minute: parts.minute ?? 0))
        }, for: .valueChanged)
    }

    private func apply(_ state: SettingsViewModel.State) {
        let animated = view.window != nil
        reminderSwitch.setOn(state.isReminderOn, animated: animated)
        timePicker.date = calendar.date(bySettingHour: state.time.hour, minute: state.time.minute, second: 0, of: Date()) ?? Date()
        let target = state.isReminderOn ? 2 : 1
        guard target != displayedReminderRows else { return }
        let timeRow = IndexPath(row: 1, section: Section.reminder.rawValue)
        displayedReminderRows = target
        if !isViewLoaded || !animated {
            tableView.reloadData()
        } else if target == 2 {
            tableView.insertRows(at: [timeRow], with: .fade)
        } else {
            tableView.deleteRows(at: [timeRow], with: .fade)
        }
    }

    private func presentPermissionDeniedAlert() {
        let alert = UIAlertController(
            title: "Notifications are off",
            message: "Allow notifications for Mood Journal in Settings to get a daily reminder.",
            preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Open Settings", style: .default) { [weak self] _ in
            guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
            self?.openURL(url)
        })
        present(alert, animated: true)
    }

    private func presentDeleteConfirmation() {
        let alert = UIAlertController(
            title: "Delete all entries?",
            message: "Every entry on this device will be removed. This cannot be undone.",
            preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete All", style: .destructive) { [weak self] _ in
            self?.viewModel.deleteAllEntries()
        })
        present(alert, animated: true)
    }

    override func numberOfSections(in tableView: UITableView) -> Int {
        Section.allCases.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Section(rawValue: section) == .reminder ? displayedReminderRows : 1
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch (Section(rawValue: indexPath.section), indexPath.row) {
        case (.reminder, 0):
            return SettingsRowCell(title: "Daily reminder", control: reminderSwitch)
        case (.reminder, _):
            timePicker.sizeToFit()
            let cell = SettingsRowCell(title: "Reminder time", control: timePicker)
            cell.accessibilityIdentifier = "settings.timePicker"
            return cell
        default:
            return makeDeleteCell()
        }
    }

    private func makeDeleteCell() -> UITableViewCell {
        let cell = UITableViewCell()
        var content = cell.defaultContentConfiguration()
        content.text = "Delete all entries"
        content.textProperties.font = .rounded(.body)
        content.textProperties.adjustsFontForContentSizeCategory = true
        content.textProperties.color = Theme.destructive
        content.textProperties.alignment = .center
        cell.contentConfiguration = content
        cell.backgroundColor = Theme.card
        cell.accessibilityIdentifier = "settings.deleteAll"
        cell.accessibilityTraits = .button
        return cell
    }

    override func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        Section(rawValue: section) == .data ? "Removes every mood entry from this device." : nil
    }

    override func tableView(_ tableView: UITableView, willDisplayFooterView view: UIView, forSection section: Int) {
        (view as? UITableViewHeaderFooterView)?.textLabel?.textColor = Theme.textSecondary
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard Section(rawValue: indexPath.section) == .data else { return }
        presentDeleteConfirmation()
    }
}
