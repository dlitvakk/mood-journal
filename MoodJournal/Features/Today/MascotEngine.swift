import Foundation

enum MascotAnimation: Equatable {
    case idle, bounce, shake, droop
}

struct MascotState: Equatable {
    let mood: Mood?
    let animation: MascotAnimation
    let phrase: String
}

struct MascotEngine {
    private let calendar: Calendar
    private let now: () -> Date
    private let pickIndex: (Int) -> Int

    init(
        calendar: Calendar = .current,
        now: @escaping () -> Date = Date.init,
        pickIndex: @escaping (Int) -> Int = { Int.random(in: 0..<$0) }
    ) {
        self.calendar = calendar
        self.now = now
        self.pickIndex = pickIndex
    }

    func initialState(lastEntry: MoodEntry?) -> MascotState {
        guard let lastEntry, calendar.isDate(lastEntry.date, inSameDayAs: now()) else {
            return MascotState(mood: nil, animation: .idle, phrase: "Hi, how are you?")
        }
        return MascotState(mood: lastEntry.mood, animation: .idle, phrase: phrase(for: lastEntry.mood))
    }

    func reaction(to mood: Mood) -> MascotState {
        let animation: MascotAnimation
        switch mood {
        case .awful, .bad: animation = .shake
        case .okay: animation = .droop
        case .good, .great: animation = .bounce
        }
        return MascotState(mood: mood, animation: animation, phrase: phrase(for: mood))
    }

    private func phrase(for mood: Mood) -> String {
        let phrases: [String]
        switch mood {
        case .awful:
            phrases = ["It happens. I’m here. 🫂", "Take it one moment at a time.", "You don’t have to figure it all out today."]
        case .bad:
            phrases = ["I’m glad you checked in.", "It’s okay to take a breather.", "Give yourself a little room today."]
        case .okay:
            phrases = ["Thanks for checking in.", "Some days just go by. That’s okay.", "I’m here if you feel like checking in later."]
        case .good:
            phrases = ["Glad things feel good today.", "Hope you get more moments like this.", "That sounds like a day worth remembering."]
        case .great:
            phrases = ["That’s wonderful to hear!", "Take a moment to enjoy it.", "Look at you shining today! ☀️"]
        }
        let index = pickIndex(phrases.count)
        return phrases[phrases.indices.contains(index) ? index : 0]
    }
}
