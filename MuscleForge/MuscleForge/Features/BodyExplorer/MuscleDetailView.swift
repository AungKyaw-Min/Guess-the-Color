import SwiftUI

/// Detail sheet shown when a muscle is selected in the Body Explorer.
struct MuscleDetailView: View {
    let muscle: Muscle
    @Environment(TrainingStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    private var exercises: [Exercise] {
        muscle.exerciseIDs.compactMap { MuscleCatalog.exercise(id: $0) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 14) {
                        Image(systemName: muscle.group.symbol)
                            .font(.title)
                            .frame(width: 52, height: 52)
                            .background(Color.accentColor.opacity(0.15), in: RoundedRectangle(cornerRadius: 12))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(muscle.name).font(.headline)
                            Text(muscle.group.displayName).font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    Text(muscle.summary)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }

                Section("Recommended exercises") {
                    ForEach(exercises) { exercise in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(exercise.name)
                                Text(exercise.equipment.displayName)
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if let pr = store.personalRecord(for: exercise.id) {
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("PR").font(.caption2).foregroundStyle(.secondary)
                                    Text("\(Int(pr.bestWeight)) lb").font(.subheadline.bold())
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(muscle.group.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
