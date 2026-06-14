import SwiftUI
import SwiftData
import Charts

/// Long-term progress: per-exercise strength curve, percent increase, PRs, and
/// year-over-year volume.
struct ProgressDashboardView: View {
    @Environment(TrainingStore.self) private var store
    @State private var selectedExerciseID: String = "bench_press"

    private var sets: [SetEntry] { store.allSets() }

    private var curve: [ProgressCalculator.StrengthPoint] {
        ProgressCalculator.strengthCurve(for: selectedExerciseID, from: sets)
    }

    /// Percent increase from the first to the most recent top weight for the chosen lift.
    private var percentIncrease: Double? {
        guard let first = curve.first?.topWeight, let last = curve.last?.topWeight else { return nil }
        return ProgressCalculator.percentChange(from: first, to: last)
    }

    private var yearOverYear: ProgressCalculator.YearOverYear {
        let samples = sets.compactMap { set -> (date: Date, value: Double)? in
            guard let date = set.session?.date else { return nil }
            return (date, set.volume)
        }
        return ProgressCalculator.yearOverYear(samples: samples)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    exercisePicker
                    headlineCard
                    chartCard
                    yearOverYearCard
                }
                .padding()
            }
            .navigationTitle("Progress")
            .background(Color(.systemGroupedBackground))
        }
    }

    private var exercisePicker: some View {
        Picker("Exercise", selection: $selectedExerciseID) {
            ForEach(MuscleCatalog.exercises) { Text($0.name).tag($0.id) }
        }
        .pickerStyle(.menu)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var headlineCard: some View {
        CardSection(title: "Progress on \(MuscleCatalog.displayName(forExercise: selectedExerciseID))") {
            if let pct = percentIncrease, let first = curve.first, let last = curve.last {
                VStack(alignment: .leading, spacing: 8) {
                    Text(String(format: "%+.0f%%", pct))
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .foregroundStyle(pct >= 0 ? .green : .red)
                    Text("\(Int(first.topWeight)) lb → \(Int(last.topWeight)) lb")
                        .font(.headline)
                    Text("from \(first.date.formatted(.dateTime.month().year())) to \(last.date.formatted(.dateTime.month().year()))")
                        .font(.caption).foregroundStyle(.secondary)
                }
            } else {
                Text("Log this lift a few times to see your progress.")
                    .font(.callout).foregroundStyle(.secondary)
            }
        }
    }

    private var chartCard: some View {
        CardSection(title: "Estimated 1RM over time") {
            if curve.count > 1 {
                Chart(curve) { point in
                    LineMark(x: .value("Date", point.date),
                             y: .value("Est. 1RM", point.estimatedOneRepMax))
                        .interpolationMethod(.monotone)
                    AreaMark(x: .value("Date", point.date),
                             y: .value("Est. 1RM", point.estimatedOneRepMax))
                        .opacity(0.15)
                        .interpolationMethod(.monotone)
                }
                .frame(height: 200)
            } else {
                Text("Not enough data yet.").font(.callout).foregroundStyle(.secondary)
            }
        }
    }

    private var yearOverYearCard: some View {
        CardSection(title: "Year over year (total volume)") {
            HStack(spacing: 16) {
                StatCard(title: "Last 12 months",
                         value: volume(yearOverYear.recentTotal), symbol: "calendar", tint: .blue)
                StatCard(title: "Prior 12 months",
                         value: volume(yearOverYear.previousTotal), symbol: "calendar", tint: .gray)
            }
            if let pct = yearOverYear.percentChange {
                Text(String(format: "%+.0f%% vs. the year before", pct))
                    .font(.subheadline.bold())
                    .foregroundStyle(pct >= 0 ? .green : .red)
            }
        }
    }

    private func volume(_ v: Double) -> String {
        if v >= 1000 { return String(format: "%.0fk lb", v / 1000) }
        return "\(Int(v)) lb"
    }
}
