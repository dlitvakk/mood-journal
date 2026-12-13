import Foundation

enum Mood: Int, Codable, CaseIterable, Comparable {
    case awful = 1, bad, okay, good, great

    var title: String {
        switch self {
        case .awful: return "Awful"
        case .bad: return "Bad"
        case .okay: return "Okay"
        case .good: return "Good"
        case .great: return "Great"
        }
    }

    var symbolName: String {
        switch self {
        case .awful: return "cloud.bolt.rain.fill"
        case .bad: return "cloud.rain.fill"
        case .okay: return "cloud.fill"
        case .good: return "sun.min.fill"
        case .great: return "sun.max.fill"
        }
    }

    static func < (lhs: Mood, rhs: Mood) -> Bool { lhs.rawValue < rhs.rawValue }
}
