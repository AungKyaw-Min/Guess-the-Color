import SwiftUI

/// Leaderboards by total volume, current streak, or improvement %. MVP uses a local mock
/// service with the current user inserted at their real rank.
struct LeaderboardView: View {
    @Environment(TrainingStore.self) private var store
    @State private var metric: LeaderboardMetric = .volume

    private var entries: [LeaderboardEntry] {
        store.leaderboard.entries(metric: metric,
                                  currentUserValue: currentValue,
                                  currentUserName: store.currentProfile().displayName)
    }

    private var currentValue: Double {
        switch metric {
        case .volume: return store.totalVolume
        case .streak: return Double(store.currentStreak)
        case .improvement: return improvementValue
        }
    }

    /// Best percent increase across the user's lifts (their headline improvement).
    private var improvementValue: Double {
        var best = 0.0
        for exercise in MuscleCatalog.exercises {
            let curve = ProgressCalculator.strengthCurve(for: exercise.id, from: store.allSets())
            if let first = curve.first?.topWeight, let last = curve.last?.topWeight,
               let pct = ProgressCalculator.percentChange(from: first, to: last) {
                best = max(best, pct)
            }
        }
        return best
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Metric", selection: $metric) {
                    ForEach(LeaderboardMetric.allCases) { Text($0.displayName).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding()

                List(entries) { entry in
                    HStack(spacing: 14) {
                        Text("\(entry.rank)")
                            .font(.headline.monospacedDigit())
                            .frame(width: 34)
                            .foregroundStyle(rankColor(entry.rank))
                        Text(entry.name)
                            .fontWeight(entry.isCurrentUser ? .bold : .regular)
                        Spacer()
                        Text(entry.valueText)
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    .listRowBackground(entry.isCurrentUser ? Color.accentColor.opacity(0.12) : nil)
                }
                .listStyle(.plain)
            }
            .navigationTitle("Leaderboard")
        }
    }

    private func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .brown
        default: return .secondary
        }
    }
}
