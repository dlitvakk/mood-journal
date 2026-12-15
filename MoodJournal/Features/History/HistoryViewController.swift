import Combine
import UIKit

final class HistoryViewController: UIViewController {
    private struct Row: Hashable {
        let id: UUID
        let entry: MoodEntry

        static func == (lhs: Row, rhs: Row) -> Bool { lhs.id == rhs.id }
        func hash(into hasher: inout Hasher) { hasher.combine(id) }
    }

    private let viewModel: HistoryViewModel
    private let repository: MoodRepository
    private let calendar: Calendar
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let searchController = UISearchController(searchResultsController: nil)
    private var dataSource: UITableViewDiffableDataSource<Date, Row>!
    private var subscriptions = Set<AnyCancellable>()
    private var deletedEntry: MoodEntry?
    private var selectedFilter: HistoryViewModel.MoodFilter = .all
    private var undoWorkItem: DispatchWorkItem?
    private let undoBanner = UIStackView()

    init(viewModel: HistoryViewModel, repository: MoodRepository, calendar: Calendar) {
        self.viewModel = viewModel
        self.repository = repository
        self.calendar = calendar
        super.init(nibName: nil, bundle: nil)
        title = "History"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    deinit { undoWorkItem?.cancel() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        configureSearch()
        configureFilter()
        configureTable()
        configureUndoBanner()
        bindViewModel()
    }

    private func configureSearch() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search notes"
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }

    private func configureFilter() {
        let item = UIBarButtonItem(title: "Filter: All", style: .plain, target: nil, action: nil)
        item.accessibilityIdentifier = "history.filter"
        item.menu = makeFilterMenu()
        navigationItem.rightBarButtonItem = item
    }

    private func makeFilterMenu() -> UIMenu {
        let actions = HistoryViewModel.MoodFilter.allCases.map { filter in
            UIAction(title: filter.title,
                     state: filter == selectedFilter ? .on : .off) { [weak self] _ in
                guard let self else { return }
                self.selectedFilter = filter
                self.viewModel.filter(by: filter)
                self.navigationItem.rightBarButtonItem?.title = "Filter: \(filter.title)"
                self.navigationItem.rightBarButtonItem?.menu = self.makeFilterMenu()
            }
        }
        return UIMenu(title: "Filter by mood", children: actions)
    }

    private func configureTable() {
        tableView.backgroundColor = Theme.background
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 92
        tableView.accessibilityIdentifier = "history.table"
        tableView.register(HistoryEntryCell.self, forCellReuseIdentifier: HistoryEntryCell.reuseIdentifier)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        dataSource = UITableViewDiffableDataSource<Date, Row>(tableView: tableView) { [weak self] table, indexPath, row in
            guard let self,
                  let cell = table.dequeueReusableCell(withIdentifier: HistoryEntryCell.reuseIdentifier,
                                                       for: indexPath) as? HistoryEntryCell else { return UITableViewCell() }
            cell.configure(with: row.entry, calendar: self.calendar)
            cell.accessibilityIdentifier = "history.cell.\(row.id.uuidString)"
            return cell
        }
        dataSource.defaultRowAnimation = .fade
        tableView.delegate = self
    }

    private func configureUndoBanner() {
        undoBanner.axis = .horizontal
        undoBanner.alignment = .center
        undoBanner.spacing = Theme.Spacing.m
        undoBanner.isLayoutMarginsRelativeArrangement = true
        undoBanner.directionalLayoutMargins = .init(top: Theme.Spacing.s, leading: Theme.Spacing.l,
                                                    bottom: Theme.Spacing.s, trailing: Theme.Spacing.l)
        undoBanner.backgroundColor = Theme.card
        undoBanner.layer.cornerRadius = Theme.Radius.card
        undoBanner.layer.shadowOpacity = 0.15
        undoBanner.layer.shadowRadius = 8
        undoBanner.isHidden = true
        undoBanner.translatesAutoresizingMaskIntoConstraints = false

        let message = UILabel()
        message.text = "Entry deleted"
        message.font = .rounded(.body, weight: .medium)
        message.textColor = Theme.textPrimary
        let undo = UIButton(type: .system)
        undo.setTitle("Undo", for: .normal)
        undo.titleLabel?.font = .rounded(.body, weight: .semibold)
        undo.addAction(UIAction { [weak self] _ in self?.undoDelete() }, for: .primaryActionTriggered)
        [message, undo].forEach(undoBanner.addArrangedSubview)
        view.addSubview(undoBanner)
        NSLayoutConstraint.activate([
            undoBanner.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: Theme.Spacing.l),
            undoBanner.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -Theme.Spacing.l),
            undoBanner.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -Theme.Spacing.l)
        ])
    }

    private func bindViewModel() {
        viewModel.$sections
            .receive(on: DispatchQueue.main)
            .sink { [weak self] sections in self?.apply(sections) }
            .store(in: &subscriptions)
        viewModel.$isEmpty
            .removeDuplicates()
            .sink { [weak self] empty in self?.renderEmptyState(isEmpty: empty) }
            .store(in: &subscriptions)
    }

    private func apply(_ sections: [HistorySection]) {
        let existingItems = Set(dataSource.snapshot().itemIdentifiers)

        var snapshot = NSDiffableDataSourceSnapshot<Date, Row>()

        for section in sections {
            snapshot.appendSections([section.id])

            let rows = section.entries.map {
                Row(id: $0.id, entry: $0)
            }

            snapshot.appendItems(rows, toSection: section.id)

            let updatedItems = rows.filter {
                existingItems.contains($0)
            }

            if !updatedItems.isEmpty {
                snapshot.reloadItems(updatedItems)
            }
        }

        dataSource.apply(snapshot, animatingDifferences: true)
    }

    private func renderEmptyState(isEmpty: Bool) {
        if isEmpty {
            var configuration = UIContentUnavailableConfiguration.empty()
            configuration.text = "No entries yet"
            configuration.button = UIButton.Configuration.filled()
            configuration.button.title = "Add your first"
            configuration.button.baseBackgroundColor = Theme.accent
            configuration.button.baseForegroundColor = Theme.onAccent
            configuration.buttonProperties.primaryAction = UIAction { [weak self] _ in
                self?.tabBarController?.selectedIndex = 0
            }
            contentUnavailableConfiguration = configuration
            view.accessibilityIdentifier = "history.empty"
        } else {
            contentUnavailableConfiguration = nil
            view.accessibilityIdentifier = nil
        }
    }

    private func delete(_ entry: MoodEntry) {
        undoWorkItem?.cancel()
        deletedEntry = entry
        repository.delete(id: entry.id)
        undoBanner.isHidden = false
        let work = DispatchWorkItem { [weak self] in
            self?.deletedEntry = nil
            self?.undoBanner.isHidden = true
        }
        undoWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: work)
    }

    private func undoDelete() {
        guard let entry = deletedEntry else { return }
        undoWorkItem?.cancel()
        deletedEntry = nil
        undoBanner.isHidden = true
        repository.add(entry)
    }
}

extension HistoryViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        viewModel.search(searchController.searchBar.text ?? "")
    }
}

extension HistoryViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        dataSource.snapshot().sectionIdentifiers.indices.contains(section)
            ? viewModel.sections.first(where: { $0.id == dataSource.snapshot().sectionIdentifiers[section] })?.title
            : nil
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let row = dataSource.itemIdentifier(for: indexPath) else { return }
        let model = EntryDetailViewModel(entry: row.entry, repository: repository)
        navigationController?.pushViewController(EntryDetailViewController(viewModel: model, calendar: calendar), animated: true)
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        guard let row = dataSource.itemIdentifier(for: indexPath) else { return nil }
        let action = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            self?.delete(row.entry)
            completion(true)
        }
        action.image = UIImage(systemName: "trash")
        return UISwipeActionsConfiguration(actions: [action])
    }
}
