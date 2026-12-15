import Combine
import UIKit

final class InsightsViewController: UIViewController {
    private static let chartHeight: CGFloat = 180
    private static let cardMascotSize: CGFloat = 56
    private static let emptyMascotSize: CGFloat = 160
    private static let sideMargin: CGFloat = 20

    private let viewModel: InsightsViewModel
    private let scroll = UIScrollView()
    private let stack = UIStackView()
    private let period = UISegmentedControl(items: InsightsViewModel.Period.allCases.map { "\($0.rawValue) days" })
    private let content = UIStackView()
    private let chart: MoodChartView
    private let cardsRow = UIStackView()
    private let streakCard = UIStackView()
    private let streakValue = UILabel()
    private let topMoodCard = UIStackView()
    private let topMoodValue = UILabel()
    private let topMoodMascot = MascotView()
    private let tagsCard = UIStackView()
    private let tagRows = UIStackView()
    private let emptyState = UIStackView()
    private let emptyMascot = MascotView()
    private var subscriptions = Set<AnyCancellable>()
    private var renderedPeriod: InsightsViewModel.Period?

    init(viewModel: InsightsViewModel, calendar: Calendar) {
        self.viewModel = viewModel
        chart = MoodChartView(calendar: calendar)
        super.init(nibName: nil, bundle: nil)
        title = "Insights"
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        configureLayout()
        configurePeriod()
        configureCards()
        configureEmptyState()
        updateCardsAxis()
        registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (controller: InsightsViewController, _) in
            controller.updateCardsAxis()
        }
        viewModel.statePublisher.sink { [weak self] state in self?.render(state) }.store(in: &subscriptions)
    }

    private func configureLayout() {
        scroll.alwaysBounceVertical = true
        scroll.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = Theme.Spacing.l
        stack.translatesAutoresizingMaskIntoConstraints = false
        content.axis = .vertical
        content.spacing = Theme.Spacing.l
        view.addSubview(scroll)
        scroll.addSubview(stack)
        [period, content, emptyState].forEach(stack.addArrangedSubview)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: Theme.Spacing.s),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -Theme.Spacing.xl),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor, constant: Self.sideMargin),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -Self.sideMargin),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -2 * Self.sideMargin)
        ])
    }

    private func configurePeriod() {
        period.selectedSegmentIndex = 0
        period.selectedSegmentTintColor = Theme.accent
        // System segmented controls keep a fixed text size; a scaled font would not fit the segments.
        period.setTitleTextAttributes([.foregroundColor: Theme.onAccent], for: .selected)
        period.setTitleTextAttributes([.foregroundColor: Theme.textPrimary], for: .normal)
        period.accessibilityIdentifier = "insights.period"
        period.addAction(UIAction { [weak self] action in
            guard let control = action.sender as? UISegmentedControl else { return }
            self?.viewModel.select(InsightsViewModel.Period.allCases[control.selectedSegmentIndex])
        }, for: .valueChanged)
    }

    private func configureCards() {
        let chartCard = UIStackView()
        fill(chartCard, with: [chart], isAccessibilityElement: false)
        // Below required, so a hidden stack can collapse it to zero without a constraint conflict.
        let chartHeight = chart.heightAnchor.constraint(equalToConstant: Self.chartHeight)
        chartHeight.priority = .required - 1
        chartHeight.isActive = true

        streakValue.font = .rounded(.title2, weight: .semibold)
        streakValue.adjustsFontForContentSizeCategory = true
        streakValue.textColor = Theme.textPrimary
        streakValue.numberOfLines = 0
        fill(streakCard, with: [makeCaption("🔥 Streak"), streakValue], isAccessibilityElement: true)
        streakCard.accessibilityIdentifier = "insights.streak"

        topMoodValue.font = .rounded(.title3, weight: .semibold)
        topMoodValue.adjustsFontForContentSizeCategory = true
        topMoodValue.textColor = Theme.textPrimary
        topMoodValue.numberOfLines = 0
        prepare(topMoodMascot, size: Self.cardMascotSize)
        let topMoodText = UIStackView(arrangedSubviews: [makeCaption("Most often"), topMoodValue])
        topMoodText.axis = .vertical
        topMoodText.spacing = Theme.Spacing.xs
        let topMoodRow = UIStackView(arrangedSubviews: [topMoodMascot, topMoodText])
        topMoodRow.spacing = Theme.Spacing.s
        topMoodRow.alignment = .center
        fill(topMoodCard, with: [topMoodRow], isAccessibilityElement: true)
        topMoodCard.accessibilityIdentifier = "insights.topMood"

        cardsRow.spacing = Theme.Spacing.l
        cardsRow.distribution = .fillEqually
        [streakCard, topMoodCard].forEach(cardsRow.addArrangedSubview)

        tagRows.axis = .vertical
        tagRows.spacing = Theme.Spacing.s
        let tagsTitle = UILabel()
        tagsTitle.text = "What affects you"
        tagsTitle.font = .rounded(.headline)
        tagsTitle.adjustsFontForContentSizeCategory = true
        tagsTitle.textColor = Theme.textPrimary
        tagsTitle.numberOfLines = 0
        tagsTitle.accessibilityTraits.insert(.header)
        fill(tagsCard, with: [tagsTitle, tagRows], isAccessibilityElement: false)
        tagsCard.accessibilityIdentifier = "insights.tags"

        [chartCard, cardsRow, tagsCard].forEach(content.addArrangedSubview)
    }

    private func configureEmptyState() {
        prepare(emptyMascot, size: Self.emptyMascotSize)
        let message = UILabel()
        message.text = "Add a few entries to see your patterns"
        message.font = .rounded(.body)
        message.adjustsFontForContentSizeCategory = true
        message.textColor = Theme.textSecondary
        message.textAlignment = .center
        message.numberOfLines = 0
        emptyState.axis = .vertical
        emptyState.alignment = .center
        emptyState.spacing = Theme.Spacing.l
        emptyState.isLayoutMarginsRelativeArrangement = true
        emptyState.directionalLayoutMargins = .init(top: Theme.Spacing.xxl, leading: 0, bottom: 0, trailing: 0)
        [emptyMascot, message].forEach(emptyState.addArrangedSubview)
        emptyState.isAccessibilityElement = true
        emptyState.accessibilityLabel = message.text
        emptyState.accessibilityIdentifier = "insights.empty"
    }

    private func render(_ state: InsightsViewModel.State) {
        switch state {
        case .loading:
            content.isHidden = true
            emptyState.isHidden = true
        case .empty:
            content.isHidden = true
            emptyState.isHidden = false
        case .loaded(let summary):
            emptyState.isHidden = true
            content.isHidden = false
            render(summary)
        }
    }

    private func render(_ summary: InsightsViewModel.Summary) {
        chart.update(days: summary.days, animated: renderedPeriod != summary.period)
        renderedPeriod = summary.period

        let days = summary.streak == 1 ? "1 day" : "\(summary.streak) days"
        streakValue.text = days
        streakCard.accessibilityLabel = "Streak: \(days)"

        topMoodValue.text = summary.mostFrequentMood?.title ?? "—"
        topMoodMascot.preview(mood: summary.mostFrequentMood)
        topMoodCard.accessibilityLabel = "Most often: \(summary.mostFrequentMood?.title ?? "no entries")"

        tagRows.arrangedSubviews.forEach { $0.removeFromSuperview() }
        if summary.topTags.isEmpty {
            tagRows.addArrangedSubview(makeCaption("Tag a few entries to see what affects your mood"))
        } else {
            summary.topTags.map(makeTagRow).forEach(tagRows.addArrangedSubview)
        }
    }

    private func updateCardsAxis() {
        cardsRow.axis = traitCollection.preferredContentSizeCategory.isAccessibilityCategory ? .vertical : .horizontal
    }

    static func deltaText(_ delta: Double) -> String {
        let tenths = (delta * 10).rounded()
        let sign = tenths > 0 ? "+" : tenths < 0 ? "−" : ""
        return "\(sign)\(String(format: "%.1f", abs(tenths) / 10))"
    }

    private func makeTagRow(_ impact: TagImpact) -> UILabel {
        let label = UILabel()
        label.text = "\(impact.tag.title) \(Self.deltaText(impact.delta))"
        label.font = .rounded(.body, weight: .medium)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = impact.delta >= 0 ? Mood.good.color : Mood.awful.color
        label.numberOfLines = 0
        return label
    }

    private func makeCaption(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .rounded(.subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = Theme.textSecondary
        label.numberOfLines = 0
        return label
    }

    private func fill(_ card: UIStackView, with views: [UIView], isAccessibilityElement: Bool) {
        card.axis = .vertical
        card.spacing = Theme.Spacing.s
        card.isLayoutMarginsRelativeArrangement = true
        card.directionalLayoutMargins = .init(top: Theme.Spacing.l, leading: Theme.Spacing.l,
                                              bottom: Theme.Spacing.l, trailing: Theme.Spacing.l)
        card.backgroundColor = Theme.card
        card.layer.cornerRadius = Theme.Radius.card
        card.isAccessibilityElement = isAccessibilityElement
        views.forEach(card.addArrangedSubview)
    }

    private func prepare(_ mascot: MascotView, size: CGFloat) {
        mascot.accessibilityIdentifier = nil
        mascot.isAccessibilityElement = false
        mascot.setVisible(false)
        mascot.preview(mood: nil)
        let constraints = [mascot.widthAnchor.constraint(equalToConstant: size),
                           mascot.heightAnchor.constraint(equalToConstant: size)]
        constraints.forEach { $0.priority = .required - 1 }
        NSLayoutConstraint.activate(constraints)
    }
}
