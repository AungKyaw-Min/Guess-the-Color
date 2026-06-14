import Foundation

/// Computes activity streaks from a set of active dates. Pure & testable.
enum StreakTracker {

    /// The current streak ending today (or yesterday — a one-day grace so an evening logger
    /// doesn't "lose" the streak at midnight).
    static func currentStreak(activeDates: [Date], today: Date = .now) -> Int {
        let calendar = Calendar.current
        let days = Set(activeDates.map { calendar.startOfDay(for: $0) })
        guard !days.isEmpty else { return 0 }

        var streak = 0
        var cursor = calendar.startOfDay(for: today)

        // Allow the streak to "anchor" on today or yesterday.
        if !days.contains(cursor) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: cursor),
                  days.contains(yesterday) else {
                return 0
            }
            cursor = yesterday
        }

        while days.contains(cursor) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }

    /// The longest streak anywhere in the history.
    static func longestStreak(activeDates: [Date]) -> Int {
        let calendar = Calendar.current
        let days = Set(activeDates.map { calendar.startOfDay(for: $0) }).sorted()
        guard !days.isEmpty else { return 0 }

        var longest = 1
        var run = 1
        for i in 1..<days.count {
            if let prev = calendar.date(byAdding: .day, value: 1, to: days[i - 1]),
               prev == days[i] {
                run += 1
                longest = max(longest, run)
            } else {
                run = 1
            }
        }
        return longest
    }
}
