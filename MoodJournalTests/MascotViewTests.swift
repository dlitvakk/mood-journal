import UIKit
import XCTest
@testable import MoodJournal

@MainActor
final class MascotViewTests: XCTestCase {
    func testBodyGradientsMatchTheExportForAllSixPosesInBothAppearances() throws {
        let expected: [(Mood?, [UInt32], [UInt32])] = [
            (nil, [0xEEF1F6, 0xD2D7E0], [0xB7BDCD, 0x9098AF]),
            (.awful, [0xC5C9E1, 0x848BB8], [0xB0B6DE, 0x878FC6]),
            (.bad, [0xD7D6EE, 0xA6A4D1], [0xC3C1EE, 0xA19EDB]),
            (.okay, [0xDFECF9, 0xB5CEE6], [0xAFCFEE, 0x86B2DB]),
            (.good, [0xFFEAD1, 0xF2C99B], [0xF6CDA0, 0xE6AE71]),
            (.great, [0xFFDAD3, 0xF2ACA0], [0xF9B6B0, 0xEB8F87])
        ]
        let view = MascotView()
        trackForMemoryLeaks(view)
        for (style, isDark) in [(UIUserInterfaceStyle.light, false), (.dark, true)] {
            view.traitOverrides.userInterfaceStyle = style
            view.updateTraitsIfNeeded()
            for (mood, light, dark) in expected {
                view.preview(mood: mood)
                let gradient = try bodyGradient(in: view)
                let colors = try XCTUnwrap(gradient.colors as? [CGColor])
                XCTAssertEqual(colors.map(hex), isDark ? dark : light, "Incorrect export colors for \(String(describing: mood))")
                XCTAssertEqual(gradient.locations, [0, 1])
                XCTAssertEqual(gradient.startPoint.y, 51.507 / MascotArtwork.size.height, accuracy: 0.001)
                XCTAssertEqual(gradient.endPoint.y, 162 / MascotArtwork.size.height, accuracy: 0.001)
            }
        }
    }

    func testPreviewUpdatesAppearanceWithoutReplacingTheSavedPhrase() throws {
        let view = MascotView(reduceMotion: { true })
        trackForMemoryLeaks(view)
        view.traitOverrides.userInterfaceStyle = .light
        view.updateTraitsIfNeeded()
        view.apply(MascotState(mood: .bad, animation: .shake, phrase: "I’m here."), animated: false)

        view.preview(mood: .good)
        let colors = try XCTUnwrap(bodyGradient(in: view).colors as? [CGColor])
        XCTAssertEqual(colors.map(hex), [0xFFEAD1, 0xF2C99B])
        XCTAssertEqual(view.accessibilityIdentifier, "today.mascot")
        XCTAssertEqual(view.accessibilityLabel, "I’m here.")
        XCTAssertTrue(view.accessibilityTraits.contains(.image))
        XCTAssertTrue(animationKeys(in: view).isEmpty)
    }

    func testReduceMotionKeepsTheNewExpressionWithoutStartingAnyMotion() throws {
        let view = MascotView(reduceMotion: { true }, blinkInterval: {
            XCTFail("Reduce Motion should prevent the blink timer")
            return 30
        })
        let window = try host(view)
        defer { window.isHidden = true }

        view.apply(MascotState(mood: .great, animation: .bounce, phrase: "Wonderful!"), animated: true)

        XCTAssertEqual(view.accessibilityLabel, "Wonderful!")
        XCTAssertNotNil(try bodyGradient(in: view).mask)
        XCTAssertTrue(animationKeys(in: view).isEmpty)
    }

    func testPreviewIsStaticAndSavedReactionStopsWhenHiddenOrInactive() throws {
        let view = MascotView(reduceMotion: { false }, blinkInterval: { 30 })
        let window = try host(view)
        defer { window.isHidden = true }

        XCTAssertTrue(animationKeys(in: view).contains("breathing"))
        view.preview(mood: .good)
        XCTAssertEqual(animationKeys(in: view), ["breathing"])

        view.apply(MascotState(mood: .bad, animation: .shake, phrase: "A moment to breathe."), animated: true)
        XCTAssertTrue(animationKeys(in: view).contains("expression"))
        XCTAssertTrue(animationKeys(in: view).contains("reaction"))

        view.setVisible(false)
        XCTAssertTrue(animationKeys(in: view).isEmpty)
        view.setVisible(true)
        XCTAssertEqual(animationKeys(in: view), ["breathing"])

        NotificationCenter.default.post(name: UIScene.willDeactivateNotification, object: window.windowScene)
        XCTAssertTrue(animationKeys(in: view).isEmpty)
        NotificationCenter.default.post(name: UIScene.didActivateNotification, object: window.windowScene)
        XCTAssertEqual(animationKeys(in: view), ["breathing"])
    }

    func testBlinkUsesOneTimerAndReleasesTheViewWhenDetached() throws {
        let blinked = expectation(description: "After a completed blink, schedule the next blink")
        var scheduledCount = 0
        let view = MascotView(reduceMotion: { false }, blinkInterval: {
            scheduledCount += 1
            if scheduledCount == 2 { blinked.fulfill() }
            return scheduledCount == 1 ? 0.01 : 30
        })
        trackForMemoryLeaks(view)
        let window = try host(view)
        defer { window.isHidden = true }

        wait(for: [blinked], timeout: 3)
        XCTAssertEqual(scheduledCount, 2)
        view.removeFromSuperview()
        XCTAssertTrue(animationKeys(in: view).isEmpty)
    }

    private func host(_ view: MascotView) throws -> UIWindow {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        let controller = UIViewController()
        window.rootViewController = controller
        window.isHidden = false
        controller.view.addSubview(view)
        view.frame = CGRect(x: 0, y: 0, width: 240, height: 200)
        view.layoutIfNeeded()
        NotificationCenter.default.post(name: UIScene.didActivateNotification, object: scene)
        return window
    }

    private func bodyGradient(in view: MascotView) throws -> CAGradientLayer {
        try XCTUnwrap(layers(in: view.layer).compactMap { $0 as? CAGradientLayer }.first {
            abs($0.startPoint.y - 51.507 / MascotArtwork.size.height) < 0.001
        })
    }

    private func animationKeys(in view: MascotView) -> Set<String> {
        Set(layers(in: view.layer).flatMap { $0.animationKeys() ?? [] })
    }

    private func layers(in layer: CALayer) -> [CALayer] {
        [layer] + (layer.sublayers ?? []).flatMap { layers(in: $0) }
    }

    private func hex(_ color: CGColor) -> UInt32 {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        UIColor(cgColor: color).getRed(&red, green: &green, blue: &blue, alpha: nil)
        return UInt32((red * 255).rounded()) << 16
            | UInt32((green * 255).rounded()) << 8
            | UInt32((blue * 255).rounded())
    }
}
