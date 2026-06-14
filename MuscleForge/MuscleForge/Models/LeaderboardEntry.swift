import Foundation

/// One row in a leaderboard.
struct LeaderboardEntry: Identifiable, Hashable {
    let id: UUID
    let rank: Int
    let name: String
    /// The metric value formatted for display (e.g. "128,400 lb" or "42 days").
    let valueText: String
    /// Raw value used for sorting.
    let rawValue: Double
    let isCurrentUser: Bool

    init(id: UUID = UUID(), rank: Int, name: String, valueText: String,
         rawValue: Double, isCurrentUser: Bool = false) {
        self.id = id
        self.rank = rank
        self.name = name
        self.valueText = valueText
        self.rawValue = rawValue
        self.isCurrentUser = isCurrentUser
    }
}

/// The metric a leaderboard ranks by.
enum LeaderboardMetric: String, CaseIterable, Identifiable {
    case volume, streak, improvement

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .volume: return "Volume"
        case .streak: return "Streak"
        case .improvement: return "Improvement"
        }
    }
}
