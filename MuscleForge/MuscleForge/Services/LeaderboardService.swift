import Foundation

/// Abstraction over a leaderboard source. The MVP ships a local mock; a networked
/// implementation can drop in later without touching the UI.
protocol LeaderboardService {
    func entries(metric: LeaderboardMetric, currentUserValue: Double, currentUserName: String) -> [LeaderboardEntry]
}

/// A believable local leaderboard seeded with mock competitors. The current user is inserted
/// at the correct rank based on their real value.
struct LocalLeaderboardService: LeaderboardService {

    private struct Competitor { let name: String; let volume: Double; let streak: Double; let improvement: Double }

    private let competitors: [Competitor] = [
        Competitor(name: "Mia \"Quads\" Tan",   volume: 184_300, streak: 58, improvement: 41),
        Competitor(name: "Diego Strong",         volume: 162_900, streak: 33, improvement: 67),
        Competitor(name: "Priya Peaks",          volume: 151_200, streak: 91, improvement: 28),
        Competitor(name: "Sam Summit",           volume: 138_700, streak: 22, improvement: 120),
        Competitor(name: "Lena Lift",            volume: 121_450, streak: 14, improvement: 55),
        Competitor(name: "Kenji Core",           volume: 109_800, streak: 47, improvement: 33),
        Competitor(name: "Ada Ascent",           volume:  98_300, streak: 12, improvement: 210),
        Competitor(name: "Noah Knurling",        volume:  87_600, streak:  9, improvement: 19),
        Competitor(name: "Yuki Yoga",            volume:  72_100, streak: 70, improvement: 24),
    ]

    func entries(metric: LeaderboardMetric, currentUserValue: Double, currentUserName: String) -> [LeaderboardEntry] {
        let valueFor: (Competitor) -> Double = { c in
            switch metric {
            case .volume: return c.volume
            case .streak: return c.streak
            case .improvement: return c.improvement
            }
        }
        let format: (Double) -> String = { v in
            switch metric {
            case .volume: return Self.intFormatter.string(from: NSNumber(value: v)).map { "\($0) lb" } ?? "\(Int(v)) lb"
            case .streak: return "\(Int(v)) days"
            case .improvement: return "+\(Int(v))%"
            }
        }

        var rows = competitors.map { (name: $0.name, value: valueFor($0), isUser: false) }
        rows.append((name: currentUserName, value: currentUserValue, isUser: true))
        rows.sort { $0.value > $1.value }

        return rows.enumerated().map { index, row in
            LeaderboardEntry(rank: index + 1, name: row.name,
                             valueText: format(row.value), rawValue: row.value,
                             isCurrentUser: row.isUser)
        }
    }

    private static let intFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 0
        return f
    }()
}
