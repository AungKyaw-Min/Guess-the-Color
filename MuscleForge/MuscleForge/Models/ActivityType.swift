import Foundation

/// The kinds of activity MuscleForge tracks. Each feeds the same XP / streak / leaderboard
/// systems so cross-training always counts.
enum ActivityType: String, CaseIterable, Codable, Identifiable, Hashable {
    case strength, yoga, hiking, climbing, cardio

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .strength: return "Strength"
        case .yoga: return "Yoga"
        case .hiking: return "Hiking"
        case .climbing: return "Climbing"
        case .cardio: return "Cardio"
        }
    }

    var symbol: String {
        switch self {
        case .strength: return "dumbbell.fill"
        case .yoga: return "figure.yoga"
        case .hiking: return "figure.hiking"
        case .climbing: return "figure.climbing"
        case .cardio: return "figure.run"
        }
    }

    /// Whether this activity tracks distance & elevation (outdoor) vs. duration only.
    var tracksDistance: Bool {
        self == .hiking || self == .climbing
    }
}
