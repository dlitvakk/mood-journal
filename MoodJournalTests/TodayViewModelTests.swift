import Combine
import XCTest
@testable import MoodJournal

@MainActor
final class TodayViewModelTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 7200)!
        return calendar
    }

    private let fixedDate = Date(timeIntervalSince1970: 1_766_000_000)

    func testDraftPreviewsTheLatestChoiceWithoutChangingThePhraseOrRepository() {
        let repository = InMemoryMoodRepository()
        let model = makeModel(repository)
        let greeting = model.state.mascot

        XCTAssertFalse(model.state.canSave)
        XCTAssertNil(model.save())
        model.selectMood(.good)
        model.selectMood(.great)
        model.toggleTag(.sport)
        model.toggleTag(.friends)
        model.toggleTag(.friends)
        model.updateNote("Walk")

        XCTAssertTrue(model.state.canSave)
        XCTAssertEqual(model.state.visibleMood, .great)
        XCTAssertEqual(model.state.mascot, greeting)
        XCTAssertEqual(model.state.form.tags, [.sport])
        XCTAssertTrue(entries(in: repository).isEmpty)
    }

    func testSaveWritesOneEntryTrimsNoteAndResetsTheForm() throws {
        let repository = InMemoryMoodRepository()
        let model = makeModel(repository)
        model.selectMood(.great)
        model.toggleTag(.sport)
        model.toggleTag(.weather)
        model.updateNote("  A sunny run ☀️ \n ")
        let reaction = try XCTUnwrap(model.save())

        XCTAssertNil(model.save())
        let saved = entries(in: repository)
        XCTAssertEqual(saved.count, 1)
        XCTAssertEqual(saved.first?.mood, .great)
        XCTAssertEqual(saved.first?.note, "A sunny run ☀️")
        XCTAssertEqual(saved.first?.tags, [.sport, .weather])
        XCTAssertEqual(saved.first?.date, fixedDate)
        XCTAssertEqual(model.state.form, TodayViewModel.Form())
        XCTAssertEqual(model.state.visibleMood, .great)
        XCTAssertEqual(model.state.mascot, reaction)
        XCTAssertEqual(reaction.animation, .bounce)
    }

    func testNoteLimitCountsWholeCharactersAndAllowsSeveralEntriesAtTheSameInstant() {
        let repository = InMemoryMoodRepository()
        let model = makeModel(repository)
        let emoji = "👩🏽‍💻"
        model.updateNote(String(repeating: emoji, count: MoodEntry.maxNoteLength + 1))
        XCTAssertEqual(model.state.form.note, String(repeating: emoji, count: MoodEntry.maxNoteLength))
        model.selectMood(.bad)
        model.save()
        model.selectMood(.good)
        model.save()
        model.refresh()

        let saved = entries(in: repository)
        XCTAssertEqual(saved.count, 2)
        XCTAssertEqual(Set(saved.map(\.id)).count, 2)
        XCTAssertEqual(saved.first(where: { $0.mood == .bad })?.note.count, MoodEntry.maxNoteLength)
        XCTAssertEqual(model.state.visibleMood, .good)
    }

    func testMidnightRefreshPreservesDraftAndIgnoresYesterdaysEntry() {
        let midnight = calendar.startOfDay(for: fixedDate)
        var now = midnight.addingTimeInterval(-5)
        let repository = InMemoryMoodRepository(entries: [
            MoodEntry(id: UUID(), date: now, mood: .bad, tags: [], note: "")
        ])
        let model = makeModel(repository, now: { now })
        XCTAssertEqual(model.state.mascot.mood, .bad)
        XCTAssertEqual(model.state.mascot.animation, .idle)

        model.selectMood(.okay)
        model.updateNote("Still here")
        now = midnight
        model.refresh()

        XCTAssertNil(model.state.mascot.mood)
        XCTAssertEqual(model.state.visibleMood, .okay)
        XCTAssertEqual(model.state.form.note, "Still here")
    }

    func testControllerBindsControlsAndReleasesItselfAndItsViewModel() throws {
        let repository = InMemoryMoodRepository()
        let model = makeModel(repository)
        let controller = TodayViewController(viewModel: model)
        trackForMemoryLeaks(controller)
        controller.loadViewIfNeeded()
        let save = try XCTUnwrap(element(UIButton.self, id: "today.save", in: controller.view))
        let phrase = try XCTUnwrap(element(UILabel.self, id: "today.phrase", in: controller.view))
        let editor = try XCTUnwrap(element(UITextView.self, id: "today.note", in: controller.view))
        let initialPhrase = phrase.text
        XCTAssertFalse(save.isEnabled)
        model.selectMood(.good)
        XCTAssertTrue(save.isEnabled)
        XCTAssertEqual(phrase.text, initialPhrase)
        editor.text = "A run"
        editor.delegate?.textViewDidChange?(editor)
        save.sendActions(for: .primaryActionTriggered)
        XCTAssertFalse(save.isEnabled)
        XCTAssertNotEqual(phrase.text, initialPhrase)
        XCTAssertEqual(editor.text, "")
        XCTAssertEqual(entries(in: repository).first?.note, "A run")
    }

    private func makeModel(_ repository: MoodRepository, now: (() -> Date)? = nil) -> TodayViewModel {
        let clock = now ?? { [fixedDate] in fixedDate }
        let model = TodayViewModel(repository: repository, engine: MascotEngine(calendar: calendar, now: clock, pickIndex: { _ in 0 }),
                                   calendar: calendar, now: clock)
        trackForMemoryLeaks(model)
        return model
    }

    private func entries(in repository: MoodRepository) -> [MoodEntry] {
        var value: [MoodEntry] = []
        repository.entriesPublisher.sink { value = $0 }.cancel()
        return value
    }

    private func element<T: UIView>(_ type: T.Type, id: String, in root: UIView) -> T? {
        if root.accessibilityIdentifier == id { return root as? T }
        return root.subviews.lazy.compactMap { self.element(type, id: id, in: $0) }.first
    }
}
