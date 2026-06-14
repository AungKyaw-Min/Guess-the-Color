import Foundation

/// Maps total XP to a level and progress toward the next level.
///
/// The curve is gently quadratic so early levels come fast (quick wins) and later levels
/// take more commitment: XP required to *reach* level `n` is `50 * (n - 1)^2`.
enum LevelCurve {

    /// Total cumulative XP required to reach a given level (level 1 starts at 0 XP).
    static func xpRequired(forLevel level: Int) -> Int {
        guard level > 1 else { return 0 }
        return 50 * (level - 1) * (level - 1)
    }

    /// The level for a given amount of total XP.
    static func level(forXP xp: Int) -> Int {
        guard xp > 0 else { return 1 }
        var level = 1
        while xpRequired(forLevel: level + 1) <= xp {
            level += 1
        }
        return level
    }

    /// Progress (0...1) from the current level toward the next.
    static func progress(forXP xp: Int) -> Double {
        let current = level(forXP: xp)
        let floorXP = xpRequired(forLevel: current)
        let ceilXP = xpRequired(forLevel: current + 1)
        let span = ceilXP - floorXP
        guard span > 0 else { return 0 }
        return Double(xp - floorXP) / Double(span)
    }

    /// XP still needed to reach the next level.
    static func xpToNextLevel(forXP xp: Int) -> Int {
        let next = level(forXP: xp) + 1
        return max(0, xpRequired(forLevel: next) - xp)
    }
}
