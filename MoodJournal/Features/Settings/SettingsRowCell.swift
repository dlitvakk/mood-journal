import UIKit

final class SettingsRowCell: UITableViewCell {
    let titleLabel = UILabel()
    private let stack = UIStackView()

    var stackAxis: NSLayoutConstraint.Axis { stack.axis }

    init(title: String, control: UIView) {
        super.init(style: .default, reuseIdentifier: nil)
        backgroundColor = Theme.card
        selectionStyle = .none

        titleLabel.text = title
        titleLabel.font = .rounded(.body)
        titleLabel.textColor = Theme.textPrimary
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.numberOfLines = 0
        control.setContentHuggingPriority(.required, for: .horizontal)
        control.setContentCompressionResistancePriority(.required, for: .horizontal)

        stack.addArrangedSubview(titleLabel)
        stack.addArrangedSubview(control)
        stack.spacing = Theme.Spacing.m
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        let guide = contentView.layoutMarginsGuide
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: guide.topAnchor),
            stack.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
            contentView.heightAnchor.constraint(greaterThanOrEqualToConstant: 44)
        ])

        apply(traitCollection)
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (cell: SettingsRowCell, _) in
            cell.apply(cell.traitCollection)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    func apply(_ traits: UITraitCollection) {
        if traits.preferredContentSizeCategory.isAccessibilityCategory {
            stack.axis = .vertical
            stack.alignment = .leading
        } else {
            stack.axis = .horizontal
            stack.alignment = .center
        }
    }
}
