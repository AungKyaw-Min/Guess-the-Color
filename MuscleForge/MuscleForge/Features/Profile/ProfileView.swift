import SwiftUI

/// Profile hub: identity, level, lifetime stats, and links to Leaderboard & Rewards.
struct ProfileView: View {
    @Environment(TrainingStore.self) private var store

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    header
                    LevelProgressBar(level: store.level, progress: store.levelProgress, xpToNext: store.xpToNext)
                        .padding()
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))

                    LazyVGrid(columns: columns, spacing: 12) {
                        StatCard(title: "Total XP", value: "\(store.currentProfile().totalXP)", symbol: "star.fill", tint: .yellow)
                        StatCard(title: "Sessions", value: "\(store.sessionCount)", symbol: "checkmark.seal.fill", tint: .green)
                        StatCard(title: "Elevation climbed", value: "\(Int(store.totalElevation)) m", symbol: "mountain.2.fill", tint: .teal)
                        StatCard(title: "Longest streak", value: "\(store.longestStreak) days", symbol: "flame.fill", tint: .orange)
                    }

                    NavigationLink {
                        LeaderboardView()
                    } label: {
                        rowLabel("Leaderboard", systemImage: "list.number")
                    }
                    NavigationLink {
                        RewardsView()
                    } label: {
                        rowLabel("Rewards & badges", systemImage: "rosette")
                    }
                }
                .padding()
            }
            .navigationTitle("You")
            .background(Color(.systemGroupedBackground))
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(.accent)
            Text(store.currentProfile().displayName).font(.title2.bold())
            Text("Level \(store.level)").font(.subheadline).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
    }

    private func rowLabel(_ title: String, systemImage: String) -> some View {
        HStack {
            Label(title, systemImage: systemImage)
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(.secondary)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
        .foregroundStyle(.primary)
    }
}
