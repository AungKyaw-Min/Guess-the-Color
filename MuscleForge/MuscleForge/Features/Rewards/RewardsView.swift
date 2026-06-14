import SwiftUI
import SwiftData

/// Badges & achievements: earned and locked, with progress framing.
struct RewardsView: View {
    @Environment(TrainingStore.self) private var store
    @Query private var earned: [EarnedBadge]

    private var earnedIDs: Set<String> { Set(earned.map(\.badgeID)) }

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    summary
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(BadgeCatalog.all) { badge in
                            badgeTile(badge, unlocked: earnedIDs.contains(badge.id))
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Rewards")
            .background(Color(.systemGroupedBackground))
        }
    }

    private var summary: some View {
        CardSection(title: "Achievements") {
            Text("\(earnedIDs.count) of \(BadgeCatalog.all.count) unlocked")
                .font(.title3.bold())
            ProgressView(value: Double(earnedIDs.count), total: Double(BadgeCatalog.all.count))
                .tint(.accentColor)
        }
    }

    private func badgeTile(_ badge: Badge, unlocked: Bool) -> some View {
        VStack(spacing: 8) {
            Image(systemName: badge.symbol)
                .font(.largeTitle)
                .foregroundStyle(unlocked ? tierColor(badge.tier) : Color.secondary)
            Text(badge.title).font(.subheadline.bold()).multilineTextAlignment(.center)
            Text(badge.detail).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 150)
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
        .opacity(unlocked ? 1 : 0.5)
        .overlay(alignment: .topTrailing) {
            if !unlocked {
                Image(systemName: "lock.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(8)
            }
        }
    }

    private func tierColor(_ tier: Badge.Tier) -> Color {
        switch tier {
        case .bronze: return .brown
        case .silver: return .gray
        case .gold: return .yellow
        case .platinum: return .cyan
        }
    }
}
