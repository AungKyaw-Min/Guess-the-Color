import Foundation

enum Equipment: String, CaseIterable, Codable {
    case barbell, dumbbell, machine, cable, bodyweight, band, kettlebell, none

    var displayName: String {
        switch self {
        case .none: return "None"
        default: return rawValue.capitalized
        }
    }
}

/// A catalog exercise. Strength exercises target muscles; other activity types use the
/// activity logger directly.
struct Exercise: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let primaryMuscleIDs: [String]
    let activityType: ActivityType
    let equipment: Equipment
}
