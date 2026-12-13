import Foundation

enum MoodTag: String, Codable, CaseIterable {
    case sleep, study, work, friends, family, sport, health, weather

    var title: String {
        switch self {
        case .sleep: return "Sleep"
        case .study: return "Study"
        case .work: return "Work"
        case .friends: return "Friends"
        case .family: return "Family"
        case .sport: return "Sport"
        case .health: return "Health"
        case .weather: return "Weather"
        }
    }

    var symbolName: String {
        switch self {
        case .sleep: return "bed.double.fill"
        case .study: return "book.fill"
        case .work: return "briefcase.fill"
        case .friends: return "person.2.fill"
        case .family: return "house.fill"
        case .sport: return "figure.run"
        case .health: return "heart.fill"
        case .weather: return "cloud.sun.fill"
        }
    }
}
