import UIKit

final class HistoryEntryCell: UITableViewCell {
    static let reuseIdentifier = "HistoryEntryCell"

    private let moodStripe = UIView()
    private let moodIcon = UIImageView()
    private let timeLabel = UILabel()
    private let tagsLabel = UILabel()
    private let noteLabel = UILabel()
    private let textStack = UIStackView()
    private let row = UIStackView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        contentView.backgroundColor = Theme.card
        contentView.layer.cornerRadius = Theme.Radius.card
        selectionStyle = .default

        moodStripe.layer.cornerRadius = 2
        moodIcon.contentMode = .scaleAspectFit
        moodIcon.setContentHuggingPriority(.required, for: .horizontal)
        timeLabel.font = .rounded(.caption1, weight: .medium)
        timeLabel.textColor = Theme.textSecondary
        tagsLabel.font = .rounded(.caption1)
        tagsLabel.textColor = Theme.textSecondary
        tagsLabel.numberOfLines = 0
        noteLabel.font = .rounded(.body)
        noteLabel.textColor = Theme.textPrimary
        noteLabel.numberOfLines = 2

        textStack.axis = .vertical
        textStack.spacing = Theme.Spacing.xs
        [timeLabel, tagsLabel, noteLabel].forEach(textStack.addArrangedSubview)
        row.alignment = .center
        row.spacing = Theme.Spacing.m
        [moodStripe, moodIcon, textStack].forEach(row.addArrangedSubview)
        row.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: contentView.topAnchor, constant: Theme.Spacing.m),
            row.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -Theme.Spacing.m),
            row.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Theme.Spacing.m),
            row.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Theme.Spacing.m),
            moodStripe.widthAnchor.constraint(equalToConstant: 4),
            moodStripe.heightAnchor.constraint(greaterThanOrEqualToConstant: 48),
            moodIcon.widthAnchor.constraint(equalToConstant: 25),
            moodIcon.heightAnchor.constraint(equalToConstant: 25)
        ])
        textStack.setContentHuggingPriority(.defaultLow, for: .horizontal)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    func configure(with entry: MoodEntry, calendar: Calendar) {
        moodStripe.backgroundColor = entry.mood.color
        moodIcon.image = UIImage(systemName: entry.mood.symbolName)
        moodIcon.tintColor = entry.mood.color
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        timeLabel.text = formatter.string(from: entry.date)
        let tagText = NSMutableAttributedString(string: "")
        for (index, tag) in entry.tags.sorted(by: { $0.rawValue < $1.rawValue }).enumerated() {
            if index > 0 { tagText.append(NSAttributedString(string: "   ")) }
            if let image = UIImage(systemName: tag.symbolName)?.withTintColor(Theme.textSecondary, renderingMode: .alwaysOriginal) {
                let attachment = NSTextAttachment()
                attachment.image = image
                attachment.bounds = CGRect(x: 0, y: -2, width: 12, height: 12)
                tagText.append(NSAttributedString(attachment: attachment))
                tagText.append(NSAttributedString(string: " \(tag.title)"))
            } else {
                tagText.append(NSAttributedString(string: tag.title))
            }
        }
        tagsLabel.attributedText = tagText
        tagsLabel.isHidden = entry.tags.isEmpty
        noteLabel.text = entry.note.isEmpty ? "No note" : entry.note.components(separatedBy: .newlines).first
        accessibilityLabel = [entry.mood.title, timeLabel.text, entry.tags.map(\.title).joined(separator: ", "), noteLabel.text]
            .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ", ")
    }
}
