import SwiftUI

/// Unified logging for every activity type: strength sets, plus yoga / hiking / climbing.
struct ActivityLogView: View {
    @Environment(TrainingStore.self) private var store

    @State private var activityType: ActivityType = .strength
    @State private var rewardMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Activity", selection: $activityType) {
                        ForEach(ActivityType.allCases) { type in
                            Label(type.displayName, systemImage: type.symbol).tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                }

                if activityType == .strength {
                    StrengthLogSection { sets in
                        let reward = store.logWorkout(sets: sets)
                        present(reward)
                    }
                } else {
                    CardioLogSection(type: activityType) { duration, distance, elevation, detail in
                        let reward = store.logActivity(type: activityType, durationMinutes: duration,
                                                       distanceKm: distance, elevationGainM: elevation,
                                                       detail: detail)
                        present(reward)
                    }
                }
            }
            .navigationTitle("Log a session")
            .alert("Nice work! 💪", isPresented: rewardBinding) {
                Button("Done", role: .cancel) { rewardMessage = nil }
            } message: {
                Text(rewardMessage ?? "")
            }
        }
    }

    private var rewardBinding: Binding<Bool> {
        Binding(get: { rewardMessage != nil }, set: { if !$0 { rewardMessage = nil } })
    }

    private func present(_ reward: TrainingStore.RewardSummary) {
        var lines = ["+\(reward.xpGained) XP"]
        if reward.setNewPR { lines.append("🏆 New personal record!") }
        if let level = reward.leveledUpTo { lines.append("⬆️ Reached level \(level)!") }
        for badge in reward.newBadges { lines.append("🎖️ Badge unlocked: \(badge.title)") }
        rewardMessage = lines.joined(separator: "\n")
    }
}

/// Strength logger: build a list of sets, then finish the workout.
private struct StrengthLogSection: View {
    let onFinish: ([(exerciseID: String, weight: Double, reps: Int, rpe: Double?)]) -> Void

    @State private var exerciseID = MuscleCatalog.exercises.first?.id ?? ""
    @State private var weight = 95.0
    @State private var reps = 5
    @State private var pending: [(exerciseID: String, weight: Double, reps: Int, rpe: Double?)] = []

    var body: some View {
        Section("Add a set") {
            Picker("Exercise", selection: $exerciseID) {
                ForEach(MuscleCatalog.exercises) { Text($0.name).tag($0.id) }
            }
            Stepper(value: $weight, in: 0...1000, step: 5) {
                Text("Weight: \(Int(weight)) lb")
            }
            Stepper(value: $reps, in: 1...30) {
                Text("Reps: \(reps)")
            }
            Button {
                pending.append((exerciseID, weight, reps, nil))
            } label: {
                Label("Add set", systemImage: "plus.circle.fill")
            }
        }

        if !pending.isEmpty {
            Section("This workout") {
                ForEach(Array(pending.enumerated()), id: \.offset) { _, set in
                    HStack {
                        Text(MuscleCatalog.displayName(forExercise: set.exerciseID))
                        Spacer()
                        Text("\(Int(set.weight)) lb × \(set.reps)").foregroundStyle(.secondary)
                    }
                }
                .onDelete { pending.remove(atOffsets: $0) }

                Button {
                    onFinish(pending)
                    pending = []
                } label: {
                    Label("Finish workout", systemImage: "checkmark.circle.fill")
                }
                .foregroundStyle(.green)
            }
        }
    }
}

/// Logger for duration-based and outdoor activities.
private struct CardioLogSection: View {
    let type: ActivityType
    let onFinish: (_ duration: Double, _ distance: Double?, _ elevation: Double?, _ detail: String) -> Void

    @State private var duration = 45.0
    @State private var distance = 8.0
    @State private var elevation = 400.0
    @State private var detail = ""

    var body: some View {
        Section("Details") {
            Stepper(value: $duration, in: 5...360, step: 5) {
                Text("Duration: \(Int(duration)) min")
            }
            if type.tracksDistance {
                Stepper(value: $distance, in: 0...100, step: 0.5) {
                    Text("Distance: \(distance, specifier: "%.1f") km")
                }
                Stepper(value: $elevation, in: 0...5000, step: 20) {
                    Text("Elevation gain: \(Int(elevation)) m")
                }
            }
            TextField(detailPlaceholder, text: $detail)
        }
        Section {
            Button {
                onFinish(duration,
                         type.tracksDistance ? distance : nil,
                         type.tracksDistance ? elevation : nil,
                         detail)
                detail = ""
            } label: {
                Label("Log \(type.displayName.lowercased())", systemImage: "checkmark.circle.fill")
            }
            .foregroundStyle(.green)
        }
    }

    private var detailPlaceholder: String {
        switch type {
        case .yoga: return "Style (e.g. Vinyasa)"
        case .hiking: return "Trail name"
        case .climbing: return "Route / grade"
        default: return "Notes"
        }
    }
}
