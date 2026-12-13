import UIKit
import XCTest
@testable import MoodJournal

final class ThemeTests: XCTestCase {
    private let light = UITraitCollection(userInterfaceStyle: .light)
    private let dark = UITraitCollection(userInterfaceStyle: .dark)
    private let minimumContrast: CGFloat = 4.5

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
}
