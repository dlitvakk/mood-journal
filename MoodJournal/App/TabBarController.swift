import UIKit

final class TabBarController: UITabBarController {
    private static let iconNames = [
        "tab.today": "TabToday",
        "tab.history": "TabHistory",
        "tab.insights": "TabInsights",
        "tab.settings": "TabSettings"
    ]

    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        super.init(nibName: nil, bundle: nil)
        viewControllers = [makeToday(), makeHistory(), makeInsights(), makeSettings()]
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    private func makeToday() -> UIViewController {
        let engine = MascotEngine(calendar: dependencies.calendar, now: dependencies.now)
        let viewModel = TodayViewModel(repository: dependencies.repository, engine: engine,
                                       calendar: dependencies.calendar, now: dependencies.now)
        return wrap(TodayViewController(viewModel: viewModel), symbol: "face.smiling", id: "tab.today")
    }

    private func makeHistory() -> UIViewController {
        let viewModel = HistoryViewModel(repository: dependencies.repository,
                                         calendar: dependencies.calendar,
                                         now: dependencies.now)
        return wrap(HistoryViewController(viewModel: viewModel,
                                          repository: dependencies.repository,
                                          calendar: dependencies.calendar),
                    symbol: "clock.arrow.circlepath", id: "tab.history")
    }

    private func makeInsights() -> UIViewController {
        let viewModel = InsightsViewModel(repository: dependencies.repository,
                                          calculator: InsightsCalculator(calendar: dependencies.calendar),
                                          now: dependencies.now)
        return wrap(InsightsViewController(viewModel: viewModel, calendar: dependencies.calendar),
                    symbol: "chart.bar.xaxis", id: "tab.insights")
    }

    private func makeSettings() -> UIViewController {
        let viewModel = SettingsViewModel(store: dependencies.settingsStore,
                                          scheduler: dependencies.notifications,
                                          repository: dependencies.repository)
        return wrap(SettingsViewController(viewModel: viewModel), symbol: "gearshape", id: "tab.settings")
    }

    private func wrap(_ root: UIViewController, symbol: String, id: String) -> UINavigationController {
        let navigation = UINavigationController(rootViewController: root)
        navigation.navigationBar.prefersLargeTitles = true
        let standard = UINavigationBarAppearance()
        let scrollEdge = UINavigationBarAppearance()
        scrollEdge.configureWithTransparentBackground()
        for appearance in [standard, scrollEdge] {
            appearance.titleTextAttributes = [.foregroundColor: Theme.textPrimary]
            appearance.largeTitleTextAttributes = [.foregroundColor: Theme.textPrimary]
        }
        navigation.navigationBar.standardAppearance = standard
        navigation.navigationBar.scrollEdgeAppearance = scrollEdge
        let icon = Self.iconNames[id].flatMap { UIImage(named: $0) } ?? UIImage(systemName: symbol)
        navigation.tabBarItem = UITabBarItem(title: root.title, image: icon, selectedImage: nil)
        navigation.tabBarItem.accessibilityIdentifier = id
        return navigation
    }
}
