import Foundation

/// Awards XP and evaluates badge/achievement unlocks. The XP math is pure; badge evaluation
/// takes a snapshot of training stats so it stays testable.
enum RewardsEngine {

    // MARK: - XP

    /// XP for a strength session: a base plus a bonus scaled by volume.
    static func xp(forWorkout session: WorkoutSession) -> Int {
        let base = 25
        let volumeBonus = Int(session.totalVolume / 100)   // 1 XP per 100 units of volume
        return base + volumeBonus
    }

    /// XP for a non-strength activity, scaled by duration and (for outdoor) elevation.
    static func xp(forActivity session: ActivitySession) -> Int {
        let base = 20
        let durationBonus = Int(session.durationMinutes / 2)        // 1 XP per 2 minutes
        let elevationBonus = Int((session.elevationGainM ?? 0) / 20) // 1 XP per 20 m climbed
        return base + durationBonus + elevationBonus
    }

    // MARK: - Badge evaluation

    /// A snapshot of everything badge rules need.
    struct StatsSnapshot {
        var sessionCount: Int
        var currentStreak: Int
        var hasAnyPR: Bool
        var hasDoubledAnyLift: Bool
        var activityTypesUsed: Set<ActivityType>
        var totalElevationM: Double
        var level: Int
    }

    /// Returns the badge IDs the user now qualifies for, given a snapshot. The caller filters
    /// out already-earned badges before awarding.
    static func qualifyingBadgeIDs(for stats: StatsSnapshot) -> [String] {
        var ids: [String] = []

        if stats.sessionCount >= 1 { ids.append("first_session") }
        if stats.sessionCount >= 10 { ids.append("ten_sessions") }
        if stats.sessionCount >= 100 { ids.append("hundred_sessions") }
        if stats.currentStreak >= 7 { ids.append("streak_7") }
        if stats.currentStreak >= 30 { ids.append("streak_30") }
        if stats.hasAnyPR { ids.append("first_pr") }
        if stats.hasDoubledAnyLift { ids.append("double_strength") }
        if stats.activityTypesUsed.isSuperset(of: [.strength, .yoga, .hiking, .climbing]) {
            ids.append("all_rounder")
        }
        if stats.totalElevationM >= 1000 { ids.append("climber_1000") }
        if stats.level >= 10 { ids.append("level_10") }

        return ids
    }

    // MARK: - Daily challenges

    /// A small rotating set of daily challenges, deterministic per calendar day.
    static func challenges(for date: Date = .now) -> [DailyChallenge] {
        let pool: [DailyChallenge] = [
            DailyChallenge(id: "log_back", title: "Build Your Back", detail: "Log a back exercise today.", rewardXP: 30, targetActivity: .strength),
            DailyChallenge(id: "yoga_20", title: "Find Your Flow", detail: "Do 20 minutes of yoga.", rewardXP: 30, targetActivity: .yoga),
            DailyChallenge(id: "leg_day", title: "Never Skip Legs", detail: "Train quads, hamstrings or glutes.", rewardXP: 35, targetActivity: .strength),
            DailyChallenge(id: "step_out", title: "Touch Grass", detail: "Log a hike or a climb.", rewardXP: 40, targetActivity: .hiking),
            DailyChallenge(id: "core", title: "Solid Core", detail: "Hit your abs today.", rewardXP: 25, targetActivity: .strength),
        ]
        // Deterministically rotate: pick two based on day-of-year.
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 0
        let first = pool[day % pool.count]
        let second = pool[(day + 2) % pool.count]
        return first.id == second.id ? [first] : [first, second]
    }
}
