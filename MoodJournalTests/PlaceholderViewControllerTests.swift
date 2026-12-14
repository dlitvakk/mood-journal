import UIKit
import XCTest
@testable import MoodJournal

final class PlaceholderViewControllerTests: XCTestCase {
    private func labels(in view: UIView) -> [UILabel] {
        (view as? UILabel).map { [$0] } ?? view.subviews.flatMap(labels)
    }

    func testMessageUsesTheSecondaryTextColorOnTheAppBackground() {
        let sut = PlaceholderViewController(title: "History", symbolName: "clock", message: "Your past entries will live here.")
        trackForMemoryLeaks(sut)
        sut.loadViewIfNeeded()
        XCTAssertEqual(sut.view.backgroundColor, Theme.background)
        XCTAssertEqual(labels(in: sut.view).first?.textColor, Theme.textSecondary)
    }
}
