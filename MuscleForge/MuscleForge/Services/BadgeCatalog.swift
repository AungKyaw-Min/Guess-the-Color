import Foundation

/// Definitions of every badge/achievement the app can award.
enum BadgeCatalog {

    static let all: [Badge] = [
        Badge(id: "first_session", title: "First Rep", detail: "Log your very first session.", symbol: "figure.walk", tier: .bronze),
        Badge(id: "ten_sessions", title: "Getting Consistent", detail: "Log 10 sessions.", symbol: "10.circle.fill", tier: .bronze),
        Badge(id: "hundred_sessions", title: "Centurion", detail: "Log 100 sessions.", symbol: "100.circle.fill", tier: .gold),
        Badge(id: "streak_7", title: "Week Warrior", detail: "Reach a 7-day streak.", symbol: "flame.fill", tier: .silver),
        Badge(id: "streak_30", title: "Unstoppable", detail: "Reach a 30-day streak.", symbol: "flame.fill", tier: .gold),
        Badge(id: "first_pr", title: "Record Breaker", detail: "Set your first personal record.", symbol: "trophy.fill", tier: .silver),
        Badge(id: "double_strength", title: "Twice as Strong", detail: "Double your estimated 1RM on any lift.", symbol: "bolt.fill", tier: .gold),
        Badge(id: "all_rounder", title: "All-Rounder", detail: "Log strength, yoga, hiking and climbing.", symbol: "star.fill", tier: .silver),
        Badge(id: "climber_1000", title: "Thin Air", detail: "Climb 1,000 m of total elevation.", symbol: "mountain.2.fill", tier: .gold),
        Badge(id: "level_10", title: "Seasoned", detail: "Reach level 10.", symbol: "rosette", tier: .platinum),
    ]

    private static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    static func badge(id: String) -> Badge? { byID[id] }
}
