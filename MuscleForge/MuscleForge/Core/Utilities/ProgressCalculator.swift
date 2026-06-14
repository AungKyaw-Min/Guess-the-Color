import Foundation

/// Pure progress math. No UIKit/SwiftUI imports — fully unit-testable.
enum ProgressCalculator {

    /// Percent change from `old` to `new`. Returns `nil` when `old == 0` (undefined).
    ///
    /// Example: `percentChange(from: 10, to: 100) == 900` ("10 lb → 100 lb = +900%").
    static func percentChange(from old: Double, to new: Double) -> Double? {
        guard old != 0 else { return nil }
        return (new - old) / old * 100
    }

    /// Estimated one-rep max using the Epley formula.
    static func estimatedOneRepMaxEpley(weight: Double, reps: Int) -> Double {
        guard reps > 0 else { return 0 }
        if reps == 1 { return weight }
        return weight * (1 + Double(reps) / 30)
    }

    /// Estimated one-rep max using the Brzycki formula.
    static func estimatedOneRepMaxBrzycki(weight: Double, reps: Int) -> Double {
        guard reps > 0, reps < 37 else { return weight }
        return weight * 36 / (37 - Double(reps))
    }

    /// Default 1RM estimate used across the app (Epley).
    static func estimatedOneRepMax(weight: Double, reps: Int) -> Double {
        estimatedOneRepMaxEpley(weight: weight, reps: reps)
    }

    /// Total volume (Σ weight × reps) for a collection of sets.
    static func totalVolume<S: Sequence>(of sets: S) -> Double where S.Element == SetEntry {
        sets.reduce(0) { $0 + $1.volume }
    }

    /// Whether `candidate` is a new PR vs. the existing best estimated 1RM.
    /// Passing `nil` for `existingBest1RM` means there is no record yet (always a PR).
    static func isPersonalRecord(weight: Double, reps: Int, existingBest1RM: Double?) -> Bool {
        let candidate = estimatedOneRepMax(weight: weight, reps: reps)
        guard let best = existingBest1RM else { return true }
        return candidate > best
    }

    /// Result of a year-over-year comparison.
    struct YearOverYear {
        let recentTotal: Double
        let previousTotal: Double
        var absoluteDelta: Double { recentTotal - previousTotal }
        var percentChange: Double? {
            ProgressCalculator.percentChange(from: previousTotal, to: recentTotal)
        }
    }

    /// Compare a metric across the trailing 12 months vs. the prior 12 months.
    /// `value` extracts the comparable number from each dated sample.
    static func yearOverYear<T>(
        samples: [(date: Date, value: Double)],
        now: Date = .now
    ) -> YearOverYear {
        let calendar = Calendar.current
        guard let oneYearAgo = calendar.date(byAdding: .year, value: -1, to: now),
              let twoYearsAgo = calendar.date(byAdding: .year, value: -2, to: now) else {
            return YearOverYear(recentTotal: 0, previousTotal: 0)
        }
        var recent = 0.0
        var previous = 0.0
        for sample in samples {
            if sample.date > oneYearAgo, sample.date <= now {
                recent += sample.value
            } else if sample.date > twoYearsAgo, sample.date <= oneYearAgo {
                previous += sample.value
            }
        }
        return YearOverYear(recentTotal: recent, previousTotal: previous)
    }

    /// A point on a strength-progress curve.
    struct StrengthPoint: Identifiable {
        let id = UUID()
        let date: Date
        let estimatedOneRepMax: Double
        let topWeight: Double
    }

    /// Build a chronological strength curve for an exercise from its sets.
    /// For each calendar day, keeps the best estimated 1RM and the heaviest weight.
    static func strengthCurve(for exerciseID: String, from sets: [SetEntry]) -> [StrengthPoint] {
        let calendar = Calendar.current
        let relevant = sets.filter { $0.exerciseID == exerciseID }
        var byDay: [Date: (best1RM: Double, top: Double)] = [:]
        for set in relevant {
            guard let day = set.session?.date ?? Optional(Date.now) else { continue }
            let startOfDay = calendar.startOfDay(for: day)
            let e1rm = estimatedOneRepMax(weight: set.weight, reps: set.reps)
            let existing = byDay[startOfDay] ?? (0, 0)
            byDay[startOfDay] = (max(existing.best1RM, e1rm), max(existing.top, set.weight))
        }
        return byDay
            .map { StrengthPoint(date: $0.key, estimatedOneRepMax: $0.value.best1RM, topWeight: $0.value.top) }
            .sorted { $0.date < $1.date }
    }
}
