import UIKit

final class MoodChartView: UIView {
    private static let maxMood = Double(Mood.great.rawValue)
    private static let maxLabelledDays = 7
    private static let growDuration: CFTimeInterval = 0.35
    private static let weekdayTemplate = "EEEEE"
    private static let monthGap: CGFloat = 3
    private static let emptyOutlineAlpha: CGFloat = 0.5
    private static let emptyOutlineWidth: CGFloat = 1
    private static let emptyOutlineDash: [NSNumber] = [4, 4]

    private(set) var bars: [CAShapeLayer] = []
    private var days: [DayAverage] = []
    private(set) var weekdayLabels: [UILabel] = []
    private var growOnNextLayout = false
    private let reduceMotion: () -> Bool
    private let weekdayFormatter: DateFormatter

    init(calendar: Calendar, reduceMotion: @escaping () -> Bool = { UIAccessibility.isReduceMotionEnabled }) {
        self.reduceMotion = reduceMotion
        weekdayFormatter = DateFormatter()
        weekdayFormatter.calendar = calendar
        weekdayFormatter.timeZone = calendar.timeZone
        weekdayFormatter.setLocalizedDateFormatFromTemplate(Self.weekdayTemplate)
        super.init(frame: .zero)
        isAccessibilityElement = true
        accessibilityIdentifier = "insights.chart"
        accessibilityTraits = .image
        // Weekday letters are decoration (VoiceOver reads the summary); larger sizes would squeeze out the bars.
        maximumContentSizeCategory = .extraExtraExtraLarge
        registerForTraitChanges([UITraitUserInterfaceStyle.self, UITraitPreferredContentSizeCategory.self]) {
            (view: MoodChartView, _) in
            view.setNeedsLayout()
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    func update(days: [DayAverage], animated: Bool) {
        self.days = days
        bars.forEach { $0.removeFromSuperlayer() }
        weekdayLabels.forEach { $0.removeFromSuperview() }
        bars = days.map { _ in CAShapeLayer() }
        bars.forEach(layer.addSublayer)
        weekdayLabels = days.count <= Self.maxLabelledDays ? days.map(makeLabel) : []
        weekdayLabels.forEach(addSubview)
        accessibilityLabel = Self.summary(of: days)
        growOnNextLayout = animated && !reduceMotion()
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard !days.isEmpty else { return }
        let labelHeight = weekdayLabels.first.map { ceil($0.font.lineHeight) + Theme.Spacing.s } ?? 0
        let plot = CGRect(x: 0, y: 0, width: bounds.width, height: max(0, bounds.height - labelHeight))
        let gap: CGFloat = days.count <= Self.maxLabelledDays ? Theme.Spacing.m : Self.monthGap
        let barWidth = max(1, (plot.width - gap * CGFloat(days.count - 1)) / CGFloat(days.count))
        let emptyStroke = Theme.textSecondary.withAlphaComponent(Self.emptyOutlineAlpha).resolvedColor(with: traitCollection).cgColor

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for (index, (bar, day)) in zip(bars, days).enumerated() {
            let x = CGFloat(index) * (barWidth + gap)
            bar.anchorPoint = CGPoint(x: 0.5, y: 1)
            bar.frame = CGRect(x: x, y: plot.minY, width: barWidth, height: plot.height)
            let radius = min(barWidth / 2, Theme.Radius.chip / 2)
            if let average = day.average {
                let height = plot.height * CGFloat(average / Self.maxMood)
                let rect = CGRect(x: 0, y: plot.height - height, width: barWidth, height: height)
                bar.path = UIBezierPath(roundedRect: rect, byRoundingCorners: [.topLeft, .topRight],
                                        cornerRadii: CGSize(width: radius, height: radius)).cgPath
                bar.fillColor = Self.nearestMood(average)?.color.resolvedColor(with: traitCollection).cgColor
                bar.strokeColor = nil
                bar.lineDashPattern = nil
            } else {
                bar.path = UIBezierPath(roundedRect: CGRect(x: 0, y: 0, width: barWidth, height: plot.height)
                    .insetBy(dx: Self.emptyOutlineWidth / 2, dy: Self.emptyOutlineWidth / 2), cornerRadius: radius).cgPath
                bar.fillColor = nil
                bar.strokeColor = emptyStroke
                bar.lineWidth = Self.emptyOutlineWidth
                bar.lineDashPattern = Self.emptyOutlineDash
            }
        }
        CATransaction.commit()

        for (index, label) in weekdayLabels.enumerated() {
            let x = CGFloat(index) * (barWidth + gap)
            label.frame = CGRect(x: x, y: plot.maxY + Theme.Spacing.s / 2, width: barWidth, height: labelHeight)
        }

        if growOnNextLayout {
            growOnNextLayout = false
            for bar in bars {
                let grow = CABasicAnimation(keyPath: "transform.scale.y")
                grow.fromValue = 0
                grow.toValue = 1
                grow.duration = Self.growDuration
                grow.timingFunction = CAMediaTimingFunction(name: .easeOut)
                bar.add(grow, forKey: "grow")
            }
        }
    }

    private func makeLabel(for day: DayAverage) -> UILabel {
        let label = UILabel()
        label.text = weekdayFormatter.string(from: day.day)
        label.font = .rounded(.caption1)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = Theme.textSecondary
        label.textAlignment = .center
        label.isAccessibilityElement = false
        return label
    }

    private static func nearestMood(_ average: Double) -> Mood? {
        Mood(rawValue: Int(average.rounded()))
    }

    private static func summary(of days: [DayAverage]) -> String {
        let averages = days.compactMap(\.average)
        guard !averages.isEmpty, let mood = nearestMood(averages.reduce(0, +) / Double(averages.count)) else {
            return "No entries in the last \(days.count) days"
        }
        return "Average mood over \(days.count) days: \(mood.title)"
    }
}
