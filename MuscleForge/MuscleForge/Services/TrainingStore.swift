import Foundation
import SwiftData
import Observation

/// Central app state & actions. Wraps the SwiftData `ModelContext`, exposes computed training
/// stats, and handles logging (which awards XP, updates PRs, and unlocks badges).
@Observable
@MainActor
final class TrainingStore {

    let context: ModelContext
    let leaderboard: LeaderboardService

    /// The most recent reward outcome, surfaced to the UI for celebrations.
    var lastReward: RewardSummary?

    init(context: ModelContext, leaderboard: LeaderboardService = LocalLeaderboardService()) {
        self.context = context
        self.leaderboard = leaderboard
    }

    struct RewardSummary {
        var xpGained: Int
        var newBadges: [Badge]
        var leveledUpTo: Int?
        var setNewPR: Bool
    }

    // MARK: - Profile

    func currentProfile() -> UserProfile {
        if let existing = try? context.fetch(FetchDescriptor<UserProfile>()).first {
            return existing
        }
        let profile = UserProfile()
        context.insert(profile)
        try? context.save()
        return profile
    }

    // MARK: - Fetch helpers

    func allWorkouts() -> [WorkoutSession] {
        (try? context.fetch(FetchDescriptor<WorkoutSession>(sortBy: [SortDescriptor(\.date)]))) ?? []
    }

    func allActivities() -> [ActivitySession] {
        (try? context.fetch(FetchDescriptor<ActivitySession>(sortBy: [SortDescriptor(\.date)]))) ?? []
    }

    func allSets() -> [SetEntry] {
        (try? context.fetch(FetchDescriptor<SetEntry>())) ?? []
    }

    func personalRecord(for exerciseID: String) -> PersonalRecord? {
        let descriptor = FetchDescriptor<PersonalRecord>(
            predicate: #Predicate { $0.exerciseID == exerciseID }
        )
        return try? context.fetch(descriptor).first
    }

    // MARK: - Derived stats

    func activeDates() -> [Date] {
        allWorkouts().map(\.date) + allActivities().map(\.date)
    }

    var sessionCount: Int { allWorkouts().count + allActivities().count }
    var currentStreak: Int { StreakTracker.currentStreak(activeDates: activeDates()) }
    var longestStreak: Int { StreakTracker.longestStreak(activeDates: activeDates()) }
    var totalVolume: Double { ProgressCalculator.totalVolume(of: allSets()) }
    var totalElevation: Double { allActivities().compactMap(\.elevationGainM).reduce(0, +) }

    var level: Int { LevelCurve.level(forXP: currentProfile().totalXP) }
    var levelProgress: Double { LevelCurve.progress(forXP: currentProfile().totalXP) }
    var xpToNext: Int { LevelCurve.xpToNextLevel(forXP: currentProfile().totalXP) }

    /// Recent sets within the last `days` days (default 7).
    func recentSets(days: Int = 7) -> [SetEntry] {
        guard let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: .now) else {
            return allSets()
        }
        return allSets().filter { ($0.session?.date ?? .distantPast) >= cutoff }
    }

    // MARK: - Logging

    /// Log a strength session. Returns the reward summary.
    @discardableResult
    func logWorkout(sets: [(exerciseID: String, weight: Double, reps: Int, rpe: Double?)],
                    date: Date = .now, notes: String = "") -> RewardSummary {
        let session = WorkoutSession(date: date, notes: notes)
        context.insert(session)
        for s in sets {
            let entry = SetEntry(exerciseID: s.exerciseID, weight: s.weight, reps: s.reps, rpe: s.rpe)
            entry.session = session
            session.sets.append(entry)
            context.insert(entry)
        }

        var setPR = false
        for s in sets {
            if updatePersonalRecordIfNeeded(exerciseID: s.exerciseID, weight: s.weight, reps: s.reps, date: date) {
                setPR = true
            }
        }

        let xp = RewardsEngine.xp(forWorkout: session)
        return finishLogging(xpGained: xp, date: date, setPR: setPR)
    }

    /// Log a non-strength activity. Returns the reward summary.
    @discardableResult
    func logActivity(type: ActivityType, durationMinutes: Double, distanceKm: Double? = nil,
                     elevationGainM: Double? = nil, detail: String = "", date: Date = .now) -> RewardSummary {
        let session = ActivitySession(date: date, type: type, durationMinutes: durationMinutes,
                                      distanceKm: distanceKm, elevationGainM: elevationGainM, detail: detail)
        context.insert(session)
        let xp = RewardsEngine.xp(forActivity: session)
        return finishLogging(xpGained: xp, date: date, setPR: false)
    }

    // MARK: - Private

    private func updatePersonalRecordIfNeeded(exerciseID: String, weight: Double, reps: Int, date: Date) -> Bool {
        let existing = personalRecord(for: exerciseID)
        let isPR = ProgressCalculator.isPersonalRecord(weight: weight, reps: reps,
                                                       existingBest1RM: existing?.bestEstimated1RM)
        guard isPR else { return false }
        let e1rm = ProgressCalculator.estimatedOneRepMax(weight: weight, reps: reps)
        if let existing {
            existing.bestEstimated1RM = e1rm
            existing.bestWeight = max(existing.bestWeight, weight)
            existing.achievedOn = date
        } else {
            context.insert(PersonalRecord(exerciseID: exerciseID, bestWeight: weight,
                                          bestEstimated1RM: e1rm, achievedOn: date))
        }
        return true
    }

    private func finishLogging(xpGained: Int, date: Date, setPR: Bool) -> RewardSummary {
        let profile = currentProfile()
        let beforeLevel = LevelCurve.level(forXP: profile.totalXP)
        profile.totalXP += xpGained
        profile.lastActiveDate = date
        let afterLevel = LevelCurve.level(forXP: profile.totalXP)

        let newBadges = awardQualifyingBadges(profile: profile, setPR: setPR)
        try? context.save()

        let summary = RewardSummary(
            xpGained: xpGained,
            newBadges: newBadges,
            leveledUpTo: afterLevel > beforeLevel ? afterLevel : nil,
            setNewPR: setPR
        )
        lastReward = summary
        return summary
    }

    private func awardQualifyingBadges(profile: UserProfile, setPR: Bool) -> [Badge] {
        let snapshot = makeStatsSnapshot(profile: profile, setPR: setPR)
        let qualifying = RewardsEngine.qualifyingBadgeIDs(for: snapshot)
        let alreadyEarned = Set(profile.earnedBadges.map(\.badgeID))
        var newlyEarned: [Badge] = []
        for id in qualifying where !alreadyEarned.contains(id) {
            let earned = EarnedBadge(badgeID: id)
            profile.earnedBadges.append(earned)
            context.insert(earned)
            if let badge = BadgeCatalog.badge(id: id) { newlyEarned.append(badge) }
        }
        return newlyEarned
    }

    private func makeStatsSnapshot(profile: UserProfile, setPR: Bool) -> RewardsEngine.StatsSnapshot {
        let prs = (try? context.fetch(FetchDescriptor<PersonalRecord>())) ?? []
        let activityTypes = Set(allActivities().map(\.type)).union(allWorkouts().isEmpty ? [] : [.strength])
        return RewardsEngine.StatsSnapshot(
            sessionCount: sessionCount,
            currentStreak: currentStreak,
            hasAnyPR: !prs.isEmpty || setPR,
            hasDoubledAnyLift: hasDoubledAnyLift(),
            activityTypesUsed: activityTypes,
            totalElevationM: totalElevation,
            level: LevelCurve.level(forXP: profile.totalXP)
        )
    }

    /// True if any exercise's best estimated 1RM is at least double its earliest recorded 1RM.
    private func hasDoubledAnyLift() -> Bool {
        let sets = allSets()
        var byExercise: [String: [(date: Date, e1rm: Double)]] = [:]
        for set in sets {
            let e1rm = ProgressCalculator.estimatedOneRepMax(weight: set.weight, reps: set.reps)
            let date = set.session?.date ?? .now
            byExercise[set.exerciseID, default: []].append((date, e1rm))
        }
        for (_, points) in byExercise {
            let sorted = points.sorted { $0.date < $1.date }
            guard let first = sorted.first?.e1rm, first > 0,
                  let best = sorted.map(\.e1rm).max() else { continue }
            if best >= first * 2 { return true }
        }
        return false
    }
}
