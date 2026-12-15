import XCTest
@testable import MoodJournal

final class TabBarControllerTests: XCTestCase {
    private func makeSUT() -> TabBarController {
        let sut = TabBarController(dependencies: AppDependencies(repository: InMemoryMoodRepository()))
        trackForMemoryLeaks(sut)
        sut.loadViewIfNeeded()
        return sut
    }

    func testHasFourTabsInTheAgreedOrder() {
        let sut = makeSUT()
        XCTAssertEqual(sut.viewControllers?.map(\.tabBarItem.title),
                       ["Today", "History", "Insights", "Settings"])
    }

    func testTabsHaveAccessibilityIdentifiersForUITests() {
        let sut = makeSUT()
        XCTAssertEqual(sut.viewControllers?.map(\.tabBarItem.accessibilityIdentifier),
                       ["tab.today", "tab.history", "tab.insights", "tab.settings"])
    }

    func testEveryTabIsANavigationControllerWithLargeTitles() {
        let sut = makeSUT()
        let navigations = sut.viewControllers?.compactMap { $0 as? UINavigationController } ?? []
        XCTAssertEqual(navigations.count, 4)
        XCTAssertTrue(navigations.allSatisfy { $0.navigationBar.prefersLargeTitles })
    }

    func testEveryTabHasAnIcon() {
        let sut = makeSUT()
        XCTAssertTrue(sut.viewControllers?.allSatisfy { $0.tabBarItem.image != nil } ?? false)
    }

    func testTabIconAssetsExistAndAreRenderedAsTemplates() {
        let bundle = Bundle(for: TabBarController.self)
        for name in ["TabToday", "TabHistory", "TabInsights", "TabSettings"] {
            let image = UIImage(named: name, in: bundle, compatibleWith: nil)
            XCTAssertNotNil(image, "Missing asset \(name)")
            XCTAssertEqual(image?.renderingMode, .alwaysTemplate, "\(name) must be a template image")
        }
    }

    func testEachTabShowsItsCustomIconInOrder() {
        let sut = makeSUT()
        let bundle = Bundle(for: TabBarController.self)
        let expected = ["TabToday", "TabHistory", "TabInsights", "TabSettings"]
        let images = sut.viewControllers?.map(\.tabBarItem.image) ?? []
        XCTAssertEqual(images.count, expected.count)
        for (image, name) in zip(images, expected) {
            XCTAssertEqual(image, UIImage(named: name, in: bundle, compatibleWith: nil), "Wrong icon, expected \(name)")
        }
    }

    func testPlaceholderLoadsItsViewWithoutLeaking() {
        let placeholder = PlaceholderViewController(title: "T", symbolName: "gearshape", message: "M")
        trackForMemoryLeaks(placeholder)
        placeholder.loadViewIfNeeded()
        XCTAssertEqual(placeholder.title, "T")
        XCTAssertFalse(placeholder.view.subviews.isEmpty)
    }

    func testHistoryTabShowsTheHistoryScreenNotAPlaceholder() {
        let sut = makeSUT()
        let root = (sut.viewControllers?[1] as? UINavigationController)?.viewControllers.first
        XCTAssertTrue(root is HistoryViewController)
        XCTAssertEqual(root?.title, "History")
    }

    func testSettingsTabShowsTheSettingsScreenNotAPlaceholder() {
        let sut = makeSUT()
        let root = (sut.viewControllers?[3] as? UINavigationController)?.viewControllers.first
        XCTAssertTrue(root is SettingsViewController)
        XCTAssertEqual(root?.title, "Settings")
    }

    func testInsightsTabShowsTheInsightsScreenNotAPlaceholder() {
        let sut = makeSUT()
        let root = (sut.viewControllers?[2] as? UINavigationController)?.viewControllers.first
        XCTAssertTrue(root is InsightsViewController)
        XCTAssertEqual(root?.title, "Insights")
    }

    func testNavigationTitlesUseThePrimaryTextColor() {
        let sut = makeSUT()
        let bars = sut.viewControllers?.compactMap { ($0 as? UINavigationController)?.navigationBar } ?? []
        XCTAssertEqual(bars.count, 4)
        for bar in bars {
            XCTAssertEqual(bar.standardAppearance.largeTitleTextAttributes[.foregroundColor] as? UIColor, Theme.textPrimary)
            XCTAssertEqual(bar.scrollEdgeAppearance?.largeTitleTextAttributes[.foregroundColor] as? UIColor, Theme.textPrimary)
            XCTAssertEqual(bar.standardAppearance.titleTextAttributes[.foregroundColor] as? UIColor, Theme.textPrimary)
        }
    }
}
