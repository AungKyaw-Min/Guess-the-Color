import Foundation

/// Turns a questionnaire plus recent training history into a recommended session, biased
/// toward under-trained muscle groups. Pure and testable.
enum RecommendationEngine {

    enum TrainingGoal: String, CaseIterable, Identifiable {
        case buildMuscle, getStronger, generalFitness, mobility
        var id: String { rawValue }
        var displayName: String {
            switch self {
            case .buildMuscle: return "Build muscle"
            case .getStronger: return "Get stronger"
            case .generalFitness: return "General fitness"
            case .mobility: return "Mobility & recovery"
            }
        }
    }

    enum Experience: String, CaseIterable, Identifiable {
        case beginner, intermediate, advanced
        var id: String { rawValue }
        var displayName: String { rawValue.capitalized }
    }

    enum EquipmentAccess: String, CaseIterable, Identifiable {
        case fullGym, dumbbells, bodyweight, bands
        var id: String { rawValue }
        var displayName: String {
            switch self {
            case .fullGym: return "Full gym"
            case .dumbbells: return "Dumbbells"
            case .bodyweight: return "Bodyweight"
            case .bands: return "Bands"
            }
        }
        var allowed: Set<Equipment> {
            switch self {
            case .fullGym: return Set(Equipment.allCases)
            case .dumbbells: return [.dumbbell, .bodyweight, .none]
            case .bodyweight: return [.bodyweight, .none]
            case .bands: return [.band, .bodyweight, .none]
            }
        }
    }

    struct Questionnaire {
        var goal: TrainingGoal = .buildMuscle
        var experience: Experience = .beginner
        var equipment: EquipmentAccess = .fullGym
        var minutesAvailable: Int = 45
    }

    struct RecommendedItem: Identifiable {
        let id = UUID()
        let exercise: Exercise
        let sets: Int
        let repRange: String
        let reason: String
    }

    struct Recommendation {
        let title: String
        let items: [RecommendedItem]
        let focusGroups: [MuscleGroup]
    }

    /// Volume (weight × reps summed) per muscle group over recent history.
    /// `recentSets` should already be filtered to a recent window (e.g. last 7 days).
    static func volumeByGroup(recentSets: [SetEntry]) -> [MuscleGroup: Double] {
        var result: [MuscleGroup: Double] = [:]
        for set in recentSets {
            guard let group = MuscleCatalog.primaryGroup(forExercise: set.exerciseID) else { continue }
            result[group, default: 0] += set.volume
        }
        return result
    }

    /// The muscle groups with the least recent volume (the "under-trained" ones).
    static func underTrainedGroups(recentSets: [SetEntry], limit: Int = 3) -> [MuscleGroup] {
        let trainable = MuscleGroup.allCases.filter { $0 != .fullBody }
        let volumes = volumeByGroup(recentSets: recentSets)
        return trainable
            .sorted { (volumes[$0] ?? 0) < (volumes[$1] ?? 0) }
            .prefix(limit)
            .map { $0 }
    }

    /// Build a recommended session.
    static func recommend(questionnaire q: Questionnaire, recentSets: [SetEntry]) -> Recommendation {
        let focus = underTrainedGroups(recentSets: recentSets, limit: 3)
        let setsPerExercise: Int
        let repRange: String
        switch q.goal {
        case .getStronger:
            setsPerExercise = 5; repRange = "3–5"
        case .buildMuscle:
            setsPerExercise = 4; repRange = "8–12"
        case .generalFitness:
            setsPerExercise = 3; repRange = "10–15"
        case .mobility:
            setsPerExercise = 2; repRange = "12–20"
        }

        // Roughly one exercise per ~12 minutes available.
        let targetExerciseCount = max(3, min(6, q.minutesAvailable / 12))
        let allowed = q.equipment.allowed

        var items: [RecommendedItem] = []
        var groupIndex = 0
        while items.count < targetExerciseCount, !focus.isEmpty {
            let group = focus[groupIndex % focus.count]
            let candidates = MuscleCatalog.muscles(in: group)
                .flatMap { $0.exerciseIDs }
                .compactMap { MuscleCatalog.exercise(id: $0) }
                .filter { allowed.contains($0.equipment) }

            if let pick = candidates.first(where: { ex in !items.contains(where: { $0.exercise.id == ex.id }) }) {
                items.append(RecommendedItem(
                    exercise: pick,
                    sets: setsPerExercise,
                    repRange: repRange,
                    reason: "Your \(group.displayName.lowercased()) is under-trained this week."
                ))
            }
            groupIndex += 1
            if groupIndex > focus.count * 4 { break } // safety against infinite loop
        }

        // Fallback if filtering left us short: add accessible exercises.
        if items.isEmpty {
            for ex in MuscleCatalog.exercises where allowed.contains(ex.equipment) && items.count < targetExerciseCount {
                items.append(RecommendedItem(exercise: ex, sets: setsPerExercise, repRange: repRange,
                                             reason: "A solid all-round choice for your setup."))
            }
        }

        let title = focus.isEmpty
            ? "Balanced full-body session"
            : "Focus: " + focus.prefix(2).map { $0.displayName }.joined(separator: " & ")
        return Recommendation(title: title, items: items, focusGroups: focus)
    }
}
