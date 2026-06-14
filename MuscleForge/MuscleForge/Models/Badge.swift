import Foundation

/// A badge/achievement definition. Unlock rules are evaluated by `RewardsEngine`.
struct Badge: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let detail: String
    /// SF Symbol name.
    let symbol: String
    /// Tier used for color/sorting.
    let tier: Tier

    enum Tier: String, Codable, CaseIterable {
        case bronze, silver, gold, platinum
    }
}

/// A short-lived daily challenge that grants bonus XP.
struct DailyChallenge: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let detail: String
    let rewardXP: Int
    let targetActivity: ActivityType?
}
