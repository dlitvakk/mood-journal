import UIKit
import XCTest
@testable import MoodJournal

@MainActor
final class MoodPickerViewTests: XCTestCase {
    func testShowsAllMoodsInOrderWithSymbolsAndAccessibleNames() throws {
        let (picker, stack) = try makePicker()
        XCTAssertNil(picker.selectedMood)
        XCTAssertEqual(stack.axis, .horizontal)
        let buttons = try stack.arrangedSubviews.map { try XCTUnwrap($0 as? UIButton) }
        XCTAssertEqual(buttons.map(\.accessibilityIdentifier), ["mood.awful", "mood.bad", "mood.okay", "mood.good", "mood.great"])
        for (button, mood) in zip(buttons, Mood.allCases) {
            XCTAssertEqual(button.accessibilityLabel, mood.title)
            XCTAssertEqual(button.configuration?.attributedTitle.map { String($0.characters) }, mood.title)
            let image = try XCTUnwrap(UIImage(systemName: mood.symbolName))
            XCTAssertEqual(button.configuration?.image, image)
            XCTAssertTrue(button.accessibilityTraits.contains(.button))
            XCTAssertFalse(button.accessibilityTraits.contains(.selected))
            XCTAssertFalse(button.isSelected)
        }
    }

    func testTappingChangesSelectionBeforeNotifyingAndIgnoresARepeatTap() throws {
        let (picker, stack) = try makePicker()
        let good = try button("mood.good", in: stack)
        let great = try button("mood.great", in: stack)
        var values: [Mood] = []
        picker.onChange = { [weak picker] mood in
            XCTAssertEqual(picker?.selectedMood, mood)
            values.append(mood)
        }

        good.sendActions(for: .primaryActionTriggered)
        good.sendActions(for: .primaryActionTriggered)
        great.sendActions(for: .primaryActionTriggered)

        XCTAssertEqual(values, [.good, .great])
        XCTAssertEqual(picker.selectedMood, .great)
        XCTAssertFalse(good.isSelected)
        XCTAssertFalse(good.accessibilityTraits.contains(.selected))
        XCTAssertTrue(great.isSelected)
        XCTAssertTrue(great.accessibilityTraits.contains(.selected))
    }

    func testProgrammaticSelectAndClearUpdateTheButtonsWithoutNotifying() throws {
        let (picker, stack) = try makePicker()
        let bad = try button("mood.bad", in: stack)
        let okay = try button("mood.okay", in: stack)
        picker.onChange = { _ in XCTFail("Programmatic updates must not notify the host") }

        picker.selectedMood = .bad
        XCTAssertTrue(bad.isSelected)
        XCTAssertTrue(bad.accessibilityTraits.contains(.selected))
        let stroke = try XCTUnwrap(bad.configuration?.background.strokeColor)
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            XCTAssertEqual(stroke.resolvedColor(with: traits), Mood.bad.color.resolvedColor(with: traits))
        }
        XCTAssertGreaterThan(bad.configuration?.background.strokeWidth ?? 0, okay.configuration?.background.strokeWidth ?? 0)

        picker.selectedMood = .okay
        XCTAssertTrue(okay.isSelected)
        XCTAssertFalse(bad.isSelected)

        picker.selectedMood = nil
        XCTAssertFalse(okay.isSelected)
        XCTAssertFalse(okay.accessibilityTraits.contains(.selected))
    }

    func testFitsFiveTouchTargetsAtStandardSize() throws {
        let (picker, stack) = try makePicker()
        picker.traitOverrides.preferredContentSizeCategory = .large
        layout(picker, width: 288)

        XCTAssertEqual(stack.axis, .horizontal)
        for button in stack.arrangedSubviews {
            XCTAssertGreaterThanOrEqual(button.bounds.width, 44)
            XCTAssertGreaterThanOrEqual(button.bounds.height, 44)
            XCTAssertTrue(picker.bounds.contains(button.convert(button.bounds, to: picker)))
        }
    }

    func testUsesVerticalLayoutForAccessibilityTextSizes() throws {
        let (picker, stack) = try makePicker()
        layout(picker, width: 288)
        let standardHeight = picker.bounds.height

        picker.traitOverrides.preferredContentSizeCategory = .accessibilityExtraExtraExtraLarge
        picker.updateTraitsIfNeeded()
        XCTAssertEqual(picker.traitCollection.preferredContentSizeCategory, .accessibilityExtraExtraExtraLarge)
        layout(picker, width: 288)
        XCTAssertEqual(stack.axis, .vertical)
        XCTAssertGreaterThan(picker.bounds.height, standardHeight)
        for button in stack.arrangedSubviews {
            XCTAssertGreaterThanOrEqual(button.bounds.height, 44)
            XCTAssertTrue(picker.bounds.contains(button.convert(button.bounds, to: picker)))
        }

        picker.traitOverrides.preferredContentSizeCategory = .large
        picker.updateTraitsIfNeeded()
        layout(picker, width: 288)
        XCTAssertEqual(stack.axis, .horizontal)
    }

    func testUsesVerticalLayoutWhenWidthCannotFitFiveTouchTargets() throws {
        let (picker, stack) = try makePicker()
        picker.traitOverrides.preferredContentSizeCategory = .large
        layout(picker, width: 210)

        XCTAssertEqual(stack.axis, .vertical)
        XCTAssertTrue(stack.arrangedSubviews.allSatisfy { $0.bounds.width >= 44 })

        layout(picker, width: 288)
        XCTAssertEqual(stack.axis, .horizontal)
    }

    private func makePicker() throws -> (MoodPickerView, UIStackView) {
        let picker = MoodPickerView()
        trackForMemoryLeaks(picker)
        let stack = try XCTUnwrap(picker.subviews.compactMap { $0 as? UIStackView }.first)
        return (picker, stack)
    }

    private func button(_ id: String, in stack: UIStackView) throws -> UIButton {
        let button = stack.arrangedSubviews.first { $0.accessibilityIdentifier == id }
        return try XCTUnwrap(button as? UIButton)
    }

    private func layout(_ picker: MoodPickerView, width: CGFloat) {
        picker.frame.size.width = width
        picker.setNeedsLayout()
        picker.layoutIfNeeded()
        let target = CGSize(width: width, height: UIView.layoutFittingCompressedSize.height)
        let size = picker.systemLayoutSizeFitting(
            target,
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        picker.frame.size.height = size.height
        picker.layoutIfNeeded()
    }
}
