import UIKit
import XCTest
@testable import MoodJournal

final class ThemeTests: XCTestCase {
    private let light = UITraitCollection(userInterfaceStyle: .light)
    private let dark = UITraitCollection(userInterfaceStyle: .dark)
    private let minimumContrast: CGFloat = 4.5

    func testRoundedFontMatchesTheSystemSizeAtEveryTextSize() {
        // UIFontMetrics follows its own curve, so it lands near the system size rather than on it.
        let tolerance = 0.15
        let categories: [UIContentSizeCategory] = [.extraSmall, .large, .accessibilityExtraExtraExtraLarge]
        for category in categories {
            let traits = UITraitCollection(preferredContentSizeCategory: category)
            let system = UIFont.preferredFont(forTextStyle: .body, compatibleWith: traits).pointSize
            XCTAssertEqual(UIFont.rounded(.body, compatibleWith: traits).pointSize, system,
                           accuracy: system * tolerance, "\(category.rawValue)")
        }
    }

    private func components(_ color: UIColor, _ traits: UITraitCollection) -> (r: CGFloat, g: CGFloat, b: CGFloat) {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        color.resolvedColor(with: traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return (red, green, blue)
    }

    private func hex(_ color: UIColor, _ traits: UITraitCollection) -> String {
        let c = components(color, traits)
        return String(format: "#%02X%02X%02X", Int((c.r * 255).rounded()), Int((c.g * 255).rounded()), Int((c.b * 255).rounded()))
    }

    private func luminance(_ color: UIColor, _ traits: UITraitCollection) -> CGFloat {
        func linear(_ value: CGFloat) -> CGFloat {
            value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        let c = components(color, traits)
        return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b)
    }

    private func contrast(_ first: UIColor, _ second: UIColor, _ traits: UITraitCollection) -> CGFloat {
        let a = luminance(first, traits), b = luminance(second, traits)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    func testAccentIsLilacInLightAndDark() {
        XCTAssertEqual(hex(Theme.accent, light), "#6A5AE0")
        XCTAssertEqual(hex(Theme.accent, dark), "#9A8DFF")
    }

    func testAccentIsReadableOnTheBackgroundAndTheCardInBothAppearances() {
        for (name, traits) in [("light", light), ("dark", dark)] {
            XCTAssertGreaterThanOrEqual(contrast(Theme.accent, Theme.background, traits), minimumContrast,
                                        "accent on background, \(name)")
            XCTAssertGreaterThanOrEqual(contrast(Theme.accent, Theme.card, traits), minimumContrast,
                                        "accent on card, \(name)")
        }
    }

    func testOnAccentIsWhiteInLightAndNearBlackInDark() {
        XCTAssertEqual(hex(Theme.onAccent, light), "#FFFFFF")
        XCTAssertLessThan(luminance(Theme.onAccent, dark), 0.02)
    }

    func testOnAccentIsReadableOnTheAccentInBothAppearances() {
        for (name, traits) in [("light", light), ("dark", dark)] {
            XCTAssertGreaterThanOrEqual(contrast(Theme.onAccent, Theme.accent, traits), minimumContrast,
                                        "on-accent on accent, \(name)")
        }
    }

    func testPaletteFollowsTheFigmaMockups() {
        XCTAssertEqual(hex(Theme.background, light), "#F6F1FA")
        XCTAssertEqual(hex(Theme.card, light), "#FFFFFF")
        XCTAssertEqual(hex(Theme.textPrimary, light), "#2F2A4A")
        XCTAssertEqual(hex(Theme.textSecondary, light), "#6B6789")
        XCTAssertEqual(hex(Theme.background, dark), "#25274A")
        XCTAssertEqual(hex(Theme.card, dark), "#2C2B42")
        XCTAssertEqual(hex(Theme.textPrimary, dark), "#F1EEFF")
        XCTAssertEqual(hex(Theme.textSecondary, dark), "#B5B0D6")
    }

    func testDestructiveColorIsDeeperRedInLightAndSofterInDark() {
        XCTAssertEqual(hex(Theme.destructive, light), "#D70015")
        XCTAssertEqual(hex(Theme.destructive, dark), "#FF6B6B")
    }

    func testTextAndDestructiveColorsAreReadableOnTheBackgroundAndTheCardInBothAppearances() {
        let colors = [("primary", Theme.textPrimary), ("secondary", Theme.textSecondary), ("destructive", Theme.destructive)]
        for (name, color) in colors {
            for (mode, traits) in [("light", light), ("dark", dark)] {
                XCTAssertGreaterThanOrEqual(contrast(color, Theme.background, traits), minimumContrast, "\(name) on background, \(mode)")
                XCTAssertGreaterThanOrEqual(contrast(color, Theme.card, traits), minimumContrast, "\(name) on card, \(mode)")
            }
        }
    }
}
