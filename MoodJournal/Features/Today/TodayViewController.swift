import Combine
import UIKit

final class TodayViewController: UIViewController {
    private let viewModel: TodayViewModel
    private let scroll = UIScrollView()
    private let form = UIStackView()
    private let mascot = MascotView()
    private let phrase = UILabel()
    private let picker = MoodPickerView()
    private let tags = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    private let noteCard = UIStackView()
    private let note = UITextView()
    private let placeholder = UILabel()
    private let counter = UILabel()
    private let saveButton = UIButton(type: .system)
    private let feedback = UINotificationFeedbackGenerator()
    private var tagsHeight: NSLayoutConstraint?
    private var noteHeight: NSLayoutConstraint?
    private var tagGrid: TagGrid?
    private var renderedTags: Set<MoodTag> = []
    private var renderedMascot: MascotState?
    private var renderedMood: Mood?
    private var lastViewportHeight: CGFloat = 0
    private var subscriptions = Set<AnyCancellable>()

    init(viewModel: TodayViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        title = "Today"
        navigationItem.largeTitleDisplayMode = .never
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        configureForm()
        configureTags()
        configureNote()
        configureSave()
        picker.onChange = { [weak self] mood in self?.viewModel.selectMood(mood) }
        viewModel.$state.sink { [weak self] state in self?.render(state) }.store(in: &subscriptions)
        let notifications = NotificationCenter.default
        notifications.publisher(for: UIApplication.significantTimeChangeNotification)
            .merge(with: notifications.publisher(for: UIApplication.didBecomeActiveNotification))
            .sink { [weak self] _ in self?.viewModel.refresh() }.store(in: &subscriptions)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.refresh()
        mascot.setVisible(true)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        mascot.setVisible(false)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateTagLayout()
        noteHeight?.constant = ceil(note.font?.lineHeight ?? 20) * 2 + 16
        let viewportHeight = scroll.bounds.height
        let shrank = viewportHeight < lastViewportHeight
        lastViewportHeight = viewportHeight
        if shrank && note.isFirstResponder { revealNote() }
    }

    private func configureForm() {
        scroll.keyboardDismissMode = .interactive
        scroll.alwaysBounceVertical = true
        scroll.accessibilityIdentifier = "today.form"
        scroll.translatesAutoresizingMaskIntoConstraints = false
        form.axis = .vertical
        form.spacing = Theme.Spacing.m
        form.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        scroll.addSubview(form)
        let heroHeight = mascot.heightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.heightAnchor, multiplier: 0.34)
        heroHeight.priority = .defaultHigh
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),
            form.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: Theme.Spacing.l),
            form.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -Theme.Spacing.xl),
            form.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor, constant: 20),
            form.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -20),
            form.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -40)
        ])

        phrase.font = .preferredFont(forTextStyle: .subheadline)
        phrase.adjustsFontForContentSizeCategory = true
        phrase.numberOfLines = 0
        phrase.textAlignment = .center
        phrase.textColor = Theme.textPrimary
        phrase.accessibilityIdentifier = "today.phrase"
        phrase.isAccessibilityElement = true
        // VoiceOver reads the visible phrase once.
        mascot.isAccessibilityElement = false
        let bubble = UIStackView(arrangedSubviews: [phrase])
        bubble.axis = .vertical
        bubble.isLayoutMarginsRelativeArrangement = true
        bubble.directionalLayoutMargins = .init(top: 10, leading: 16, bottom: 10, trailing: 16)
        bubble.backgroundColor = Theme.card
        bubble.layer.cornerRadius = Theme.Radius.card
        let hero = UIStackView(arrangedSubviews: [bubble, mascot])
        hero.axis = .vertical
        hero.alignment = .center
        mascot.widthAnchor.constraint(equalTo: hero.widthAnchor).isActive = true
        bubble.widthAnchor.constraint(lessThanOrEqualTo: hero.widthAnchor).isActive = true

        let titleLabel = UILabel()
        titleLabel.text = "How are you feeling?"
        titleLabel.font = .preferredFont(forTextStyle: .title2)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.textColor = Theme.textPrimary
        titleLabel.numberOfLines = 0
        titleLabel.accessibilityTraits.insert(.header)
        [hero, titleLabel, picker, tags, noteCard, saveButton].forEach(form.addArrangedSubview)
        NSLayoutConstraint.activate([
            mascot.heightAnchor.constraint(greaterThanOrEqualToConstant: 132),
            mascot.heightAnchor.constraint(lessThanOrEqualToConstant: 244),
            heroHeight
        ])
    }

    private func configureTags() {
        tags.backgroundColor = .clear
        tags.isScrollEnabled = false
        tags.allowsMultipleSelection = true
        tags.register(TagCell.self, forCellWithReuseIdentifier: TagCell.reuseIdentifier)
        tags.dataSource = self
        tags.delegate = self
        tagsHeight = tags.heightAnchor.constraint(equalToConstant: 96)
        tagsHeight?.isActive = true
    }

    private func updateTagLayout() {
        let width = view.bounds.inset(by: view.safeAreaInsets).width - 40
        guard width > 0 else { return }
        let font = UIFont.preferredFont(forTextStyle: .subheadline, compatibleWith: traitCollection)
        let widest = MoodTag.allCases.map { ($0.title as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        let columns = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
            ? 1 : min(4, max(1, Int((width + 8) / (widest + 32))))
        let grid = TagGrid(columns: columns, width: floor((width - CGFloat(columns - 1) * 8) / CGFloat(columns)),
                           height: max(44, ceil(font.lineHeight) + 16))
        guard grid != tagGrid else { return }
        tagGrid = grid
        let size = NSCollectionLayoutSize(widthDimension: .absolute(grid.width),
                                          heightDimension: .absolute(grid.height))
        let item = NSCollectionLayoutItem(layoutSize: size)
        let row = NSCollectionLayoutGroup.horizontal(
            layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .absolute(grid.height)),
            subitems: Array(repeating: item, count: columns)
        )
        row.interItemSpacing = .fixed(8)
        let section = NSCollectionLayoutSection(group: row)
        section.interGroupSpacing = 8
        tags.setCollectionViewLayout(UICollectionViewCompositionalLayout(section: section), animated: false)
        let rows = (MoodTag.allCases.count + columns - 1) / columns
        tagsHeight?.constant = CGFloat(rows) * grid.height + CGFloat(rows - 1) * 8
    }

    private func configureNote() {
        noteCard.axis = .vertical
        noteCard.isLayoutMarginsRelativeArrangement = true
        noteCard.directionalLayoutMargins = .init(top: 0, leading: 0, bottom: 10, trailing: 14)
        noteCard.backgroundColor = Theme.card
        noteCard.layer.cornerRadius = Theme.Radius.card

        note.backgroundColor = .clear
        note.textColor = Theme.textPrimary
        note.font = .preferredFont(forTextStyle: .body)
        note.adjustsFontForContentSizeCategory = true
        note.textContainerInset = .init(top: 12, left: 10, bottom: 6, right: 10)
        note.accessibilityIdentifier = "today.note"
        note.accessibilityLabel = "Optional note"
        note.delegate = self
        let editor = UIView()
        note.translatesAutoresizingMaskIntoConstraints = false
        placeholder.translatesAutoresizingMaskIntoConstraints = false
        placeholder.text = "Optional note"
        placeholder.textColor = Theme.textSecondary
        placeholder.font = .preferredFont(forTextStyle: .body)
        placeholder.adjustsFontForContentSizeCategory = true
        placeholder.isAccessibilityElement = false
        editor.addSubview(note)
        editor.addSubview(placeholder)
        noteHeight = editor.heightAnchor.constraint(equalToConstant: 64)
        noteHeight?.isActive = true
        NSLayoutConstraint.activate([
            note.topAnchor.constraint(equalTo: editor.topAnchor),
            note.bottomAnchor.constraint(equalTo: editor.bottomAnchor),
            note.leadingAnchor.constraint(equalTo: editor.leadingAnchor),
            note.trailingAnchor.constraint(equalTo: editor.trailingAnchor),
            placeholder.topAnchor.constraint(equalTo: editor.topAnchor, constant: 12),
            placeholder.leadingAnchor.constraint(equalTo: editor.leadingAnchor, constant: 15),
            placeholder.trailingAnchor.constraint(lessThanOrEqualTo: editor.trailingAnchor, constant: -8)
        ])
        counter.font = .preferredFont(forTextStyle: .caption1)
        counter.adjustsFontForContentSizeCategory = true
        counter.textColor = Theme.textSecondary
        counter.textAlignment = .right
        counter.accessibilityIdentifier = "today.noteCount"
        noteCard.addArrangedSubview(editor)
        noteCard.addArrangedSubview(counter)
    }

    private func configureSave() {
        var config = UIButton.Configuration.filled()
        config.title = "Save"
        config.cornerStyle = .capsule
        config.baseBackgroundColor = Theme.accent
        config.baseForegroundColor = Theme.onAccent
        config.contentInsets = .init(top: 14, leading: 16, bottom: 14, trailing: 16)
        saveButton.configuration = config
        saveButton.accessibilityIdentifier = "today.save"
        saveButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 52).isActive = true
        saveButton.addAction(UIAction { [weak self] _ in self?.save() }, for: .primaryActionTriggered)
    }

    private func render(_ state: TodayViewModel.State) {
        picker.selectedMood = state.form.mood
        if state.form.tags != renderedTags {
            let changed = renderedTags.symmetricDifference(state.form.tags)
            renderedTags = state.form.tags
            for (index, tag) in MoodTag.allCases.enumerated() where changed.contains(tag) {
                let path = IndexPath(item: index, section: 0)
                if renderedTags.contains(tag) {
                    tags.selectItem(at: path, animated: false, scrollPosition: [])
                } else {
                    tags.deselectItem(at: path, animated: false)
                }
                (tags.cellForItem(at: path) as? TagCell)?.configure(tag: tag, selected: renderedTags.contains(tag))
            }
        }
        if renderedMascot != state.mascot {
            phrase.text = state.mascot.phrase
            mascot.apply(state.mascot, animated: false)
            renderedMascot = state.mascot
            renderedMood = state.mascot.mood
        }
        if renderedMood != state.visibleMood {
            mascot.preview(mood: state.visibleMood)
            renderedMood = state.visibleMood
        }
        renderNote(state.form.note)
        saveButton.isEnabled = state.canSave
    }

    private func renderNote(_ text: String) {
        guard note.markedTextRange == nil else { return }
        if note.text != text {
            let caret = min(note.selectedRange.location, text.utf16.count)
            note.text = text
            note.selectedRange = NSRange(location: caret, length: 0)
        }
        placeholder.isHidden = !text.isEmpty
        counter.text = "\(text.count)/\(MoodEntry.maxNoteLength)"
        counter.accessibilityLabel = "\(text.count) of \(MoodEntry.maxNoteLength) characters"
    }

    private func revealNote() {
        scroll.scrollRectToVisible(noteCard.convert(noteCard.bounds, to: scroll).insetBy(dx: 0, dy: -8), animated: false)
    }

    private func save() {
        guard viewModel.state.canSave else { return }
        view.endEditing(true)
        viewModel.updateNote(note.text ?? "")
        guard let reaction = viewModel.save() else { return }
        mascot.apply(reaction, animated: true)
        feedback.notificationOccurred(.success)
        if !UIAccessibility.isVoiceOverRunning {
            scroll.setContentOffset(CGPoint(x: 0, y: -scroll.adjustedContentInset.top), animated: !UIAccessibility.isReduceMotionEnabled)
        } else {
            UIAccessibility.post(notification: .announcement, argument: "Entry added. \(reaction.phrase)")
        }
    }
}

extension TodayViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        MoodTag.allCases.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: TagCell.reuseIdentifier, for: indexPath) as! TagCell
        let tag = MoodTag.allCases[indexPath.item]
        cell.configure(tag: tag, selected: renderedTags.contains(tag))
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        viewModel.toggleTag(MoodTag.allCases[indexPath.item])
    }

    func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) {
        viewModel.toggleTag(MoodTag.allCases[indexPath.item])
    }
}

extension TodayViewController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) { revealNote() }

    func textViewDidEndEditing(_ textView: UITextView) { textViewDidChange(textView) }

    func textViewDidChange(_ textView: UITextView) {
        placeholder.isHidden = !textView.text.isEmpty
        guard textView.markedTextRange == nil else { return }
        viewModel.updateNote(textView.text)
        renderNote(viewModel.state.form.note)
    }
}

private struct TagGrid: Equatable {
    let columns: Int
    let width: CGFloat
    let height: CGFloat
}

private final class TagCell: UICollectionViewCell {
    static let reuseIdentifier = "TodayTag"
    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        isAccessibilityElement = true
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 7),
            label.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -7),
            label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    func configure(tag: MoodTag, selected: Bool) {
        label.text = selected ? "✓ \(tag.title)" : tag.title
        label.textColor = selected ? Theme.accent : Theme.textPrimary
        accessibilityIdentifier = "today.tag.\(tag.rawValue)"
        accessibilityLabel = tag.title
        accessibilityTraits = selected ? [.button, .selected] : .button
        var background = UIBackgroundConfiguration.clear()
        background.backgroundColor = Theme.card
        background.cornerRadius = 22
        background.strokeColor = Theme.accent
        background.strokeWidth = selected ? 1.5 : 0
        backgroundConfiguration = background
    }
}
