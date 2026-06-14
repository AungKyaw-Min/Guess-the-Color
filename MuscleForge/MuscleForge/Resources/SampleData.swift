import Foundation
import SwiftData

/// Seeds a realistic year of history on first launch so every screen is populated and
/// demoable. Strength lifts progress over the year to make % increase and charts meaningful.
enum SampleData {

    /// Seed only if there's no profile yet (or `force` for previews/tests).
    @MainActor
    static func seedIfNeeded(in context: ModelContext, force: Bool = false) {
        let existing = (try? context.fetch(FetchDescriptor<UserProfile>())) ?? []
        guard force || existing.isEmpty else { return }

        // Fresh profile.
        let profile = UserProfile(displayName: "You", totalXP: 0, createdAt: .now)
        context.insert(profile)

        let calendar = Calendar.current
        let now = Date.now

        // Progressive strength: each lift starts light and ramps over 52 weeks.
        // (startWeight, endWeight, repsAtLog, exerciseID)
        let progressions: [(start: Double, end: Double, reps: Int, id: String)] = [
            (45, 185, 5, "bench_press"),
            (95, 315, 5, "back_squat"),
            (135, 405, 3, "deadlift"),
            (45, 135, 5, "overhead_press"),
            (30, 95, 8, "barbell_row"),
            (20, 70, 10, "barbell_curl"),
        ]

        var totalXP = 0

        // One strength workout per week for the past year.
        for week in stride(from: 52, through: 0, by: -1) {
            guard let date = calendar.date(byAdding: .weekOfYear, value: -week, to: now) else { continue }
            let t = Double(52 - week) / 52.0   // 0 → 1 over the year
            let session = WorkoutSession(date: date, notes: "")
            context.insert(session)

            // Rotate which lifts are trained to create realistic per-muscle volume.
            for (index, prog) in progressions.enumerated() where (week + index) % 2 == 0 {
                let weight = (prog.start + (prog.end - prog.start) * t).rounded()
                for _ in 0..<3 {   // 3 sets
                    let entry = SetEntry(exerciseID: prog.id, weight: weight, reps: prog.reps, rpe: 8)
                    entry.session = session
                    session.sets.append(entry)
                    context.insert(entry)
                }
            }
            totalXP += RewardsEngine.xp(forWorkout: session)

            // Update PRs from this session.
            updatePRs(from: session, in: context)
        }

        // Cross-training: yoga, hikes, climbs sprinkled across the year.
        seedActivities(in: context, now: now, calendar: calendar, totalXP: &totalXP)

        profile.totalXP = totalXP
        profile.lastActiveDate = now

        // Award badges the seeded history qualifies for.
        awardSeededBadges(profile: profile, context: context)

        try? context.save()
    }

    private static func seedActivities(in context: ModelContext, now: Date, calendar: Calendar, totalXP: inout Int) {
        func add(_ type: ActivityType, _ daysAgo: Int, duration: Double, distance: Double? = nil, elevation: Double? = nil, detail: String) {
            guard let date = calendar.date(byAdding: .day, value: -daysAgo, to: now) else { return }
            let session = ActivitySession(date: date, type: type, durationMinutes: duration,
                                          distanceKm: distance, elevationGainM: elevation, detail: detail)
            context.insert(session)
            totalXP += RewardsEngine.xp(forActivity: session)
        }
        add(.yoga, 3, duration: 30, detail: "Vinyasa flow")
        add(.yoga, 17, duration: 45, detail: "Yin")
        add(.hiking, 9, duration: 150, distance: 12.4, elevation: 640, detail: "Ridge Trail")
        add(.hiking, 40, duration: 210, distance: 18.1, elevation: 910, detail: "Summit Loop")
        add(.climbing, 21, duration: 120, distance: 0.4, elevation: 320, detail: "5.10b multi-pitch")
        add(.climbing, 75, duration: 95, distance: 0.3, elevation: 260, detail: "Bouldering V4")
    }

    private static func updatePRs(from session: WorkoutSession, in context: ModelContext) {
        for set in session.sets {
            let descriptor = FetchDescriptor<PersonalRecord>(
                predicate: #Predicate { $0.exerciseID == set.exerciseID }
            )
            let existing = try? context.fetch(descriptor).first
            let e1rm = ProgressCalculator.estimatedOneRepMax(weight: set.weight, reps: set.reps)
            if let existing {
                if e1rm > existing.bestEstimated1RM {
                    existing.bestEstimated1RM = e1rm
                    existing.bestWeight = max(existing.bestWeight, set.weight)
                    existing.achievedOn = session.date
                }
            } else {
                context.insert(PersonalRecord(exerciseID: set.exerciseID, bestWeight: set.weight,
                                              bestEstimated1RM: e1rm, achievedOn: session.date))
            }
        }
    }

    private static func awardSeededBadges(profile: UserProfile, context: ModelContext) {
        let workouts = (try? context.fetch(FetchDescriptor<WorkoutSession>())) ?? []
        let activities = (try? context.fetch(FetchDescriptor<ActivitySession>())) ?? []
        let prs = (try? context.fetch(FetchDescriptor<PersonalRecord>())) ?? []
        let activeDates = workouts.map(\.date) + activities.map(\.date)
        let elevation = activities.compactMap(\.elevationGainM).reduce(0, +)
        let activityTypes = Set(activities.map(\.type)).union(workouts.isEmpty ? [] : [.strength])

        let snapshot = RewardsEngine.StatsSnapshot(
            sessionCount: workouts.count + activities.count,
            currentStreak: StreakTracker.currentStreak(activeDates: activeDates),
            hasAnyPR: !prs.isEmpty,
            hasDoubledAnyLift: true,   // the seeded progressions more than double
            activityTypesUsed: activityTypes,
            totalElevationM: elevation,
            level: LevelCurve.level(forXP: profile.totalXP)
        )
        for id in RewardsEngine.qualifyingBadgeIDs(for: snapshot) {
            let earned = EarnedBadge(badgeID: id)
            profile.earnedBadges.append(earned)
            context.insert(earned)
        }
    }
}
