import Combine
import UIKit

final class EntryDetailViewController: UIViewController {
    private let viewModel: EntryDetailViewModel
    private let calendar: Calendar
    private let moodPicker = MoodPickerView()
    private let tagsStack = UIStackView()
    private let noteView = UITextView()
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private var subscriptions = Set<AnyCancellable>()
    private var isRendering = false

    init(viewModel: EntryDetailViewModel, calendar: Calendar) {
        self.viewModel = viewModel
        self.calendar = calendar
        super.init(nibName: nil, bundle: nil)
        title = "Edit entry"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        configureNavigation()
        navigationController?.interactivePopGestureRecognizer?.delegate = self
        configureLayout()
        configureControls()
        render()
        viewModel.$hasChanges.sink { [weak self] changed in
            self?.navigationItem.rightBarButtonItem?.isEnabled = changed
        }.store(in: &subscriptions)
        viewModel.$mood
            .removeDuplicates()
            .sink { [weak self] mood in
                self?.moodPicker.selectedMood = mood
            }.store(in: &subscriptions)
        viewModel.$tags
            .removeDuplicates()
            .sink { [weak self] tags in
                self?.renderTags(tags)
            }.store(in: &subscriptions)
    }

    private func configureNavigation() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .done, target: self, action: #selector(save))
        navigationItem.rightBarButtonItem?.accessibilityIdentifier = "detail.save"
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .close, target: self, action: #selector(requestClose))
        navigationItem.leftBarButtonItem?.accessibilityLabel = "Close"
    }

    private func configureLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStack.axis = .vertical
        contentStack.spacing = Theme.Spacing.xl
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentStack)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentStack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: Theme.Spacing.l),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -Theme.Spacing.xl),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: Theme.Spacing.l),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -Theme.Spacing.l)
        ])

        let date = UILabel()
        date.font = .rounded(.subheadline)
        date.textColor = Theme.textSecondary
        date.text = DateFormatter.localizedString(from: viewModel.entry.date, dateStyle: .full, timeStyle: .short)
        let moodTitle = sectionTitle("Mood")
        let tagsTitle = sectionTitle("Tags")
        let noteTitle = sectionTitle("Note")
        noteView.font = .rounded(.body)
        noteView.textColor = Theme.textPrimary
        noteView.backgroundColor = Theme.card
        noteView.layer.cornerRadius = Theme.Radius.chip
        noteView.isScrollEnabled = false
        noteView.accessibilityIdentifier = "detail.note"
        noteView.delegate = self
        noteView.heightAnchor.constraint(greaterThanOrEqualToConstant: 130).isActive = true

        let deleteButton = UIButton(type: .system)
        deleteButton.setTitle("Delete entry", for: .normal)
        deleteButton.setTitleColor(Theme.destructive, for: .normal)
        deleteButton.titleLabel?.font = .rounded(.body, weight: .semibold)
        deleteButton.contentHorizontalAlignment = .leading
        deleteButton.accessibilityIdentifier = "detail.delete"
        deleteButton.addAction(UIAction { [weak self] _ in self?.confirmDelete() }, for: .primaryActionTriggered)

        [date, moodTitle, moodPicker, tagsTitle, tagsStack, noteTitle, noteView, deleteButton]
            .forEach(contentStack.addArrangedSubview)
        tagsStack.axis = .vertical
        tagsStack.spacing = Theme.Spacing.s
    }

    private func configureControls() {
        moodPicker.selectedMood = viewModel.mood
        moodPicker.onChange = { [weak self] mood in self?.viewModel.select(mood: mood) }
        for tag in MoodTag.allCases {
            let button = UIButton(type: .system)
            button.contentHorizontalAlignment = .leading
            button.titleLabel?.font = .rounded(.body)
            button.accessibilityIdentifier = "detail.tag.\(tag.rawValue)"
            button.addAction(UIAction { [weak self] _ in self?.viewModel.toggle(tag: tag) }, for: .primaryActionTriggered)
            tagsStack.addArrangedSubview(button)
        }
    }

    private func render() {
        isRendering = true
        moodPicker.selectedMood = viewModel.mood
        renderTags(viewModel.tags)
        noteView.text = viewModel.note
        isRendering = false
    }

    private func renderTags(_ tags: Set<MoodTag>) {
        for (index, tag) in MoodTag.allCases.enumerated() {
            guard let button = tagsStack.arrangedSubviews[index] as? UIButton else {
                continue
            }

            let selected = tags.contains(tag)

            button.setTitle("\(selected ? "✓" : "○")  \(tag.title)", for: .normal)
            button.setTitleColor(selected ? Theme.accent : Theme.textPrimary, for: .normal)
            button.accessibilityValue = selected ? "Selected" : "Not selected"
            button.accessibilityTraits = selected ? [.button, .selected] : .button
        }
    }

    private func sectionTitle(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .rounded(.headline, weight: .semibold)
        label.textColor = Theme.textPrimary
        label.accessibilityTraits = .header
        return label
    }

    @objc private func save() {
        viewModel.save()
        navigationController?.popViewController(animated: true)
    }

    @objc private func requestClose() {
        guard viewModel.hasChanges else {
            navigationController?.popViewController(animated: true)
            return
        }
        let alert = UIAlertController(title: "Discard changes?", message: "Your edits have not been saved.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Keep editing", style: .cancel))
        alert.addAction(UIAlertAction(title: "Discard", style: .destructive) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }

    private func confirmDelete() {
        let alert = UIAlertController(title: "Delete entry?", message: "This entry will be removed from your history.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            self?.viewModel.delete()
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
}

extension EntryDetailViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        guard !isRendering else { return }
        let limited = String(textView.text.prefix(MoodEntry.maxNoteLength))
        if limited != textView.text {
            textView.text = limited
        }
        viewModel.setNote(limited)
    }

    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        guard let current = textView.text, let swiftRange = Range(range, in: current) else { return false }
        return current.replacingCharacters(in: swiftRange, with: text).count <= MoodEntry.maxNoteLength
    }
}


extension EntryDetailViewController: UIGestureRecognizerDelegate {
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard viewModel.hasChanges else { return true }
        requestClose()
        return false
    }
}
