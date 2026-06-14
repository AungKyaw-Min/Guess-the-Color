import SwiftUI
import SwiftData

/// The home screen: streak, level, today's challenges, recent PRs, and the
/// "Not sure what to train?" entry point.
struct DashboardView: View {
    @Environment(TrainingStore.self) private var store
    @Query(sort: \PersonalRecord.achievedOn, order: .reverse) private var prs: [PersonalRecord]
    @State private var showWizard = false

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    levelCard
                    statsGrid
                    notSureButton
                    challengesCard
                    recentPRsCard
                }
                .padding()
            }
            .navigationTitle("MuscleForge")
            .background(Color(.systemGroupedBackground))
            .sheet(isPresented: $showWizard) {
                RecommendationWizardView()
            }
        }
    }

    private var levelCard: some View {
        CardSection(title: "Your level") {
            LevelProgressBar(level: store.level, progress: store.levelProgress, xpToNext: store.xpToNext)
        }
    }

    private var statsGrid: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            StatCard(title: "Current streak", value: "\(store.currentStreak) days", symbol: "flame.fill", tint: .orange)
            StatCard(title: "Longest streak", value: "\(store.longestStreak) days", symbol: "calendar", tint: .pink)
            StatCard(title: "Total volume", value: volumeText, symbol: "scalemass.fill", tint: .blue)
            StatCard(title: "Sessions", value: "\(store.sessionCount)", symbol: "checkmark.seal.fill", tint: .green)
        }
    }

    private var notSureButton: some View {
        Button {
            showWizard = true
        } label: {
            HStack {
                Image(systemName: "questionmark.circle.fill")
                VStack(alignment: .leading) {
                    Text("Not sure what to train?").font(.headline)
                    Text("Get a session picked for you").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.secondary)
            }
            .padding()
            .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }

    private var challengesCard: some View {
        CardSection(title: "Today's challenges") {
            ForEach(RewardsEngine.challenges()) { challenge in
                HStack {
                    Image(systemName: challenge.targetActivity?.symbol ?? "target")
                        .foregroundStyle(.accent)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(challenge.title).font(.subheadline.bold())
                        Text(challenge.detail).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("+\(challenge.rewardXP) XP").font(.caption.bold()).foregroundStyle(.green)
                }
            }
        }
    }

    private var recentPRsCard: some View {
        CardSection(title: "Recent personal records") {
            if prs.isEmpty {
                Text("Log a lift to start setting records.").font(.callout).foregroundStyle(.secondary)
            } else {
                ForEach(prs.prefix(5)) { pr in
                    HStack {
                        Image(systemName: "trophy.fill").foregroundStyle(.yellow)
                        Text(MuscleCatalog.displayName(forExercise: pr.exerciseID))
                        Spacer()
                        Text("\(Int(pr.bestWeight)) lb").font(.subheadline.bold())
                    }
                }
            }
        }
    }

    private var volumeText: String {
        let v = store.totalVolume
        if v >= 1000 { return String(format: "%.0fk lb", v / 1000) }
        return "\(Int(v)) lb"
    }
}
