import Foundation

/// High-level muscle groups used for organization, balance analysis, and recommendations.
enum MuscleGroup: String, CaseIterable, Codable, Identifiable, Hashable {
    case chest, back, shoulders, biceps, triceps, forearms
    case abs, quads, hamstrings, glutes, calves, fullBody

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .chest: return "Chest"
        case .back: return "Back"
        case .shoulders: return "Shoulders"
        case .biceps: return "Biceps"
        case .triceps: return "Triceps"
        case .forearms: return "Forearms"
        case .abs: return "Abs"
        case .quads: return "Quads"
        case .hamstrings: return "Hamstrings"
        case .glutes: return "Glutes"
        case .calves: return "Calves"
        case .fullBody: return "Full Body"
        }
    }

    /// SF Symbol used in lists and charts.
    var symbol: String {
        switch self {
        case .chest, .fullBody: return "figure.strengthtraining.traditional"
        case .back: return "figure.rower"
        case .shoulders: return "figure.arms.open"
        case .biceps, .triceps, .forearms: return "dumbbell"
        case .abs: return "figure.core.training"
        case .quads, .hamstrings, .glutes, .calves: return "figure.run"
        }
    }
}

/// Whether a muscle is visible from the front or back of the body.
enum BodyRegion: String, Codable, CaseIterable {
    case front, back
}
