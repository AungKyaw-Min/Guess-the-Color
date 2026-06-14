import SwiftUI

/// "Not sure what to train?" — a short questionnaire that produces a recommended session
/// biased toward the user's under-trained muscle groups.
struct RecommendationWizardView: View {
    @Environment(TrainingStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var questionnaire = RecommendationEngine.Questionnaire()
    @State private var recommendation: RecommendationEngine.Recommendation?

    var body: some View {
        NavigationStack {
            Form {
                if let recommendation {
                    resultSection(recommendation)
                } else {
                    questionSection
                }
            }
            .navigationTitle(recommendation == nil ? "What to train" : "Your session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if recommendation == nil {
                        Button("Generate") { generate() }
                    } else {
                        Button("Redo") { recommendation = nil }
                    }
                }
            }
        }
    }

    private var questionSection: some View {
        Group {
            Section("Goal") {
                Picker("Goal", selection: $questionnaire.goal) {
                    ForEach(RecommendationEngine.TrainingGoal.allCases) { Text($0.displayName).tag($0) }
                }
                .pickerStyle(.menu)
            }
            Section("Experience") {
                Picker("Experience", selection: $questionnaire.experience) {
                    ForEach(RecommendationEngine.Experience.allCases) { Text($0.displayName).tag($0) }
                }
                .pickerStyle(.segmented)
            }
            Section("Equipment") {
                Picker("Equipment", selection: $questionnaire.equipment) {
                    ForEach(RecommendationEngine.EquipmentAccess.allCases) { Text($0.displayName).tag($0) }
                }
                .pickerStyle(.menu)
            }
            Section("Time available") {
                Stepper("\(questionnaire.minutesAvailable) minutes",
                        value: $questionnaire.minutesAvailable, in: 15...120, step: 5)
            }
        }
    }

    private func resultSection(_ rec: RecommendationEngine.Recommendation) -> some View {
        Group {
            Section {
                Text(rec.title).font(.headline)
                if !rec.focusGroups.isEmpty {
                    Text("Focusing your under-trained groups: " +
                         rec.focusGroups.map(\.displayName).joined(separator: ", "))
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            Section("Exercises") {
                ForEach(rec.items) { item in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(item.exercise.name).font(.subheadline.bold())
                            Spacer()
                            Text("\(item.sets) × \(item.repRange)").foregroundStyle(.secondary)
                        }
                        Text(item.reason).font(.caption).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    private func generate() {
        recommendation = RecommendationEngine.recommend(
            questionnaire: questionnaire,
            recentSets: store.recentSets(days: 7)
        )
    }
}
