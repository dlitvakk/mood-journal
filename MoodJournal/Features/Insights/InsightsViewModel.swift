import Combine
import Foundation

final class InsightsViewModel {
    enum Period: Int, CaseIterable {
        case week = 7
        case month = 30
    }

    struct Summary: Equatable {
        let period: Period
        let days: [DayAverage]
        let streak: Int
        let mostFrequentMood: Mood?
        let topTags: [TagImpact]
    }

    enum State: Equatable {
        case loading
        case empty
        case loaded(Summary)
    }

    static let maxTopTags = 3

    private let stateSubject = CurrentValueSubject<State, Never>(.loading)
    private let periodSubject = CurrentValueSubject<Period, Never>(.week)
    private var cancellable: AnyCancellable?

    init(repository: MoodRepository,
         calculator: InsightsCalculator,
         now: @escaping () -> Date = Date.init,
         queue: DispatchQueue = .global(qos: .userInitiated)) {
        cancellable = repository.entriesPublisher
            .combineLatest(periodSubject)
            .receive(on: queue)
            .map { entries, period in Self.state(entries: entries, period: period, calculator: calculator, today: now()) }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in self?.stateSubject.send(state) }
    }

    var statePublisher: AnyPublisher<State, Never> { stateSubject.eraseToAnyPublisher() }

    func select(_ period: Period) {
        periodSubject.send(period)
    }

    private static func state(entries: [MoodEntry], period: Period,
                              calculator: InsightsCalculator, today: Date) -> State {
        guard !entries.isEmpty else { return .empty }
        let days = calculator.dailyAverages(entries, days: period.rawValue, endingAt: today)
        let windowStart = days.first?.day ?? today
        let inPeriod = entries.filter { $0.date >= windowStart && $0.date <= today }
        return .loaded(Summary(period: period,
                               days: days,
                               streak: calculator.streak(entries, today: today),
                               mostFrequentMood: calculator.mostFrequentMood(inPeriod),
                               topTags: Array(calculator.tagImpacts(inPeriod).prefix(maxTopTags))))
    }
}
