import XCTest
@testable import MuscleForge

final class CoreLogicTests: XCTestCase {

    // MARK: - ProgressCalculator

    func testPercentChange() {
        // The headline example: 10 lb → 100 lb = +900%.
        XCTAssertEqual(ProgressCalculator.percentChange(from: 10, to: 100)!, 900, accuracy: 0.001)
        XCTAssertEqual(ProgressCalculator.percentChange(from: 100, to: 50)!, -50, accuracy: 0.001)
        XCTAssertNil(ProgressCalculator.percentChange(from: 0, to: 100))
    }

    func testEstimatedOneRepMax() {
        // Epley: a true single is just the weight.
        XCTAssertEqual(ProgressCalculator.estimatedOneRepMaxEpley(weight: 100, reps: 1), 100, accuracy: 0.001)
        // 100 × (1 + 10/30) = 133.33…
        XCTAssertEqual(ProgressCalculator.estimatedOneRepMaxEpley(weight: 100, reps: 10), 133.333, accuracy: 0.01)
        // Brzycki: 100 × 36 / (37 - 10) = 133.33…
        XCTAssertEqual(ProgressCalculator.estimatedOneRepMaxBrzycki(weight: 100, reps: 10), 133.333, accuracy: 0.01)
    }

    func testPersonalRecordDetection() {
        XCTAssertTrue(ProgressCalculator.isPersonalRecord(weight: 100, reps: 5, existingBest1RM: nil))
        let strong = ProgressCalculator.estimatedOneRepMax(weight: 200, reps: 5)
        XCTAssertFalse(ProgressCalculator.isPersonalRecord(weight: 100, reps: 5, existingBest1RM: strong))
        XCTAssertTrue(ProgressCalculator.isPersonalRecord(weight: 300, reps: 5, existingBest1RM: strong))
    }

    func testYearOverYear() {
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let cal = Calendar.current
        let recent = cal.date(byAdding: .month, value: -2, to: now)!
        let prior = cal.date(byAdding: .month, value: -14, to: now)!
        let yoy = ProgressCalculator.yearOverYear(
            samples: [(recent, 100), (recent, 50), (prior, 30)], now: now)
        XCTAssertEqual(yoy.recentTotal, 150, accuracy: 0.001)
        XCTAssertEqual(yoy.previousTotal, 30, accuracy: 0.001)
        XCTAssertEqual(yoy.percentChange!, 400, accuracy: 0.001)
    }

    // MARK: - LevelCurve

    func testLevelCurve() {
        XCTAssertEqual(LevelCurve.level(forXP: 0), 1)
        XCTAssertEqual(LevelCurve.xpRequired(forLevel: 2), 50)
        XCTAssertEqual(LevelCurve.xpRequired(forLevel: 3), 200)
        XCTAssertEqual(LevelCurve.level(forXP: 50), 2)
        XCTAssertEqual(LevelCurve.level(forXP: 199), 2)
        XCTAssertEqual(LevelCurve.level(forXP: 200), 3)
        XCTAssertTrue((0...1).contains(LevelCurve.progress(forXP: 120)))
    }

    // MARK: - StreakTracker

    func testCurrentStreakCountsConsecutiveDays() {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        let dates = (0..<5).map { cal.date(byAdding: .day, value: -$0, to: today)! }
        XCTAssertEqual(StreakTracker.currentStreak(activeDates: dates, today: today), 5)
    }

    func testCurrentStreakBreaksOnGap() {
        let cal = Calendar.current
        let today = cal.startOfDay(for: .now)
        let dates = [today,
                     cal.date(byAdding: .day, value: -1, to: today)!,
                     cal.date(byAdding: .day, value: -3, to: today)!]   // gap at -2
        XCTAssertEqual(StreakTracker.currentStreak(activeDates: dates, today: today), 2)
    }

    func testLongestStreak() {
        let cal = Calendar.current
        let base = cal.startOfDay(for: .now)
        // A 3-day run, a gap, then a 2-day run.
        let run1 = (0..<3).map { cal.date(byAdding: .day, value: -10 - $0, to: base)! }
        let run2 = (0..<2).map { cal.date(byAdding: .day, value: -$0, to: base)! }
        XCTAssertEqual(StreakTracker.longestStreak(activeDates: run1 + run2), 3)
    }

    // MARK: - RecommendationEngine

    func testRecommendationFocusesUnderTrainedGroups() {
        // Build sets that train chest heavily, nothing else.
        let chestSets = (0..<5).map { _ in SetEntry(exerciseID: "bench_press", weight: 100, reps: 5) }
        let groups = RecommendationEngine.underTrainedGroups(recentSets: chestSets, limit: 3)
        XCTAssertFalse(groups.contains(.chest), "Chest is well-trained, so it shouldn't be flagged as under-trained.")
        XCTAssertEqual(groups.count, 3)
    }

    func testRecommendationProducesItems() {
        let rec = RecommendationEngine.recommend(
            questionnaire: .init(goal: .buildMuscle, experience: .beginner, equipment: .fullGym, minutesAvailable: 45),
            recentSets: [])
        XCTAssertFalse(rec.items.isEmpty)
    }

    // MARK: - RewardsEngine

    func testWorkoutXPScalesWithVolume() {
        let session = WorkoutSession()
        let set = SetEntry(exerciseID: "bench_press", weight: 100, reps: 10) // volume 1000
        set.session = session
        session.sets = [set]
        // base 25 + 1000/100 = 35
        XCTAssertEqual(RewardsEngine.xp(forWorkout: session), 35)
    }

    func testBadgeQualification() {
        let stats = RewardsEngine.StatsSnapshot(
            sessionCount: 10, currentStreak: 7, hasAnyPR: true, hasDoubledAnyLift: false,
            activityTypesUsed: [.strength], totalElevationM: 0, level: 3)
        let ids = RewardsEngine.qualifyingBadgeIDs(for: stats)
        XCTAssertTrue(ids.contains("first_session"))
        XCTAssertTrue(ids.contains("ten_sessions"))
        XCTAssertTrue(ids.contains("streak_7"))
        XCTAssertTrue(ids.contains("first_pr"))
        XCTAssertFalse(ids.contains("hundred_sessions"))
        XCTAssertFalse(ids.contains("all_rounder"))
    }
}
