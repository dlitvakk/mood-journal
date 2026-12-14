import UIKit

final class MoodPickerView: UIView {
    private struct Option {
        let mood: Mood
        let button: UIButton
        let checkmark: UIImageView
    }

    private static let minimumTargetSize: CGFloat = 44

    private let stack = UIStackView()
    private let selectionFeedback = UISelectionFeedbackGenerator()
    private var options: [Option] = []

    var selectedMood: Mood? {
        didSet {
            guard selectedMood != oldValue else { return }
            updateOptions()
        }
    }

    var onChange: ((Mood) -> Void)?

    override init(frame: CGRect = .zero) {
        super.init(frame: frame)

        stack.distribution = .fillEqually
        stack.spacing = Theme.Spacing.xs
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        options = Mood.allCases.map(makeOption)
        for option in options {
            stack.addArrangedSubview(option.button)
        }
        updateOptions()

        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (view: MoodPickerView, _) in
            view.setNeedsLayout()
            view.updateOptions()
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func layoutSubviews() {
        let minimumRowWidth = CGFloat(options.count) * Self.minimumTargetSize
            + CGFloat(options.count - 1) * stack.spacing
        let needsVerticalLayout = traitCollection.preferredContentSizeCategory.isAccessibilityCategory
            || (bounds.width > 0 && bounds.width < minimumRowWidth)
        let axis: NSLayoutConstraint.Axis = needsVerticalLayout ? .vertical : .horizontal
        if stack.axis != axis {
            stack.axis = axis
            updateOptions()
        }
        super.layoutSubviews()
    }

    private func makeOption(for mood: Mood) -> Option {
        let button = UIButton(type: .system)
        button.accessibilityIdentifier = "mood.\(mood)"
        button.accessibilityLabel = mood.title
        button.addAction(UIAction { [weak self] _ in
            self?.select(mood)
        }, for: .primaryActionTriggered)

        let checkmark = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))
        checkmark.tintColor = Theme.textPrimary
        checkmark.isAccessibilityElement = false
        checkmark.translatesAutoresizingMaskIntoConstraints = false
        button.addSubview(checkmark)
        NSLayoutConstraint.activate([
            button.heightAnchor.constraint(greaterThanOrEqualToConstant: Self.minimumTargetSize),
            checkmark.topAnchor.constraint(equalTo: button.topAnchor, constant: Theme.Spacing.xs),
            checkmark.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -Theme.Spacing.xs),
            checkmark.heightAnchor.constraint(equalToConstant: 12),
            checkmark.widthAnchor.constraint(equalTo: checkmark.heightAnchor)
        ])
        return Option(mood: mood, button: button, checkmark: checkmark)
    }

    private func updateOptions() {
        let horizontal = stack.axis == .horizontal
        let preferredFont = UIFont.preferredFont(forTextStyle: .caption1, compatibleWith: traitCollection)
        let descriptor = preferredFont.fontDescriptor.withDesign(.rounded) ?? preferredFont.fontDescriptor
        let font = UIFont(descriptor: descriptor, size: preferredFont.pointSize)
        for option in options {
            let isSelected = option.mood == selectedMood
            let moodColor = option.mood.color
            var configuration = UIButton.Configuration.plain()
            configuration.attributedTitle = AttributedString(option.mood.title, attributes: AttributeContainer().font(font))
            configuration.titleLineBreakMode = .byWordWrapping
            configuration.image = UIImage(systemName: option.mood.symbolName)
            configuration.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(font: font)
            configuration.imagePlacement = horizontal ? .top : .leading
            configuration.imagePadding = horizontal ? Theme.Spacing.xs : Theme.Spacing.s
            configuration.contentInsets = horizontal
                ? NSDirectionalEdgeInsets(top: 16, leading: 4, bottom: 8, trailing: 4)
                : NSDirectionalEdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 22)
            configuration.baseForegroundColor = Theme.textPrimary
            configuration.cornerStyle = .fixed
            configuration.background.cornerRadius = Theme.Radius.chip
            configuration.background.backgroundColor = Theme.card
            configuration.background.strokeColor = moodColor
            configuration.background.strokeWidth = isSelected ? 2 : 0

            option.button.configuration = configuration
            option.button.isSelected = isSelected
            option.button.accessibilityTraits = isSelected ? [.button, .selected] : .button
            option.checkmark.isHidden = !isSelected
        }
    }

    private func select(_ mood: Mood) {
        guard selectedMood != mood else { return }
        selectedMood = mood
        selectionFeedback.selectionChanged()
        onChange?(mood)
    }
}
