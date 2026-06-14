import Foundation

/// Static catalog of muscles and exercises. User *history* is persisted via SwiftData; this
/// reference data is code so it can evolve with the app and stay in sync with the 3D model's
/// node names.
enum MuscleCatalog {

    // MARK: - Exercises

    static let exercises: [Exercise] = [
        // Chest
        Exercise(id: "bench_press", name: "Barbell Bench Press", primaryMuscleIDs: ["pectoralis_major"], activityType: .strength, equipment: .barbell),
        Exercise(id: "incline_db_press", name: "Incline Dumbbell Press", primaryMuscleIDs: ["pectoralis_major"], activityType: .strength, equipment: .dumbbell),
        Exercise(id: "push_up", name: "Push-Up", primaryMuscleIDs: ["pectoralis_major"], activityType: .strength, equipment: .bodyweight),
        // Back
        Exercise(id: "deadlift", name: "Deadlift", primaryMuscleIDs: ["latissimus_dorsi", "erector_spinae", "gluteus_maximus"], activityType: .strength, equipment: .barbell),
        Exercise(id: "pull_up", name: "Pull-Up", primaryMuscleIDs: ["latissimus_dorsi", "biceps_brachii"], activityType: .strength, equipment: .bodyweight),
        Exercise(id: "barbell_row", name: "Barbell Row", primaryMuscleIDs: ["latissimus_dorsi", "trapezius"], activityType: .strength, equipment: .barbell),
        Exercise(id: "lat_pulldown", name: "Lat Pulldown", primaryMuscleIDs: ["latissimus_dorsi"], activityType: .strength, equipment: .cable),
        // Shoulders
        Exercise(id: "overhead_press", name: "Overhead Press", primaryMuscleIDs: ["deltoids"], activityType: .strength, equipment: .barbell),
        Exercise(id: "lateral_raise", name: "Lateral Raise", primaryMuscleIDs: ["deltoids"], activityType: .strength, equipment: .dumbbell),
        Exercise(id: "shrug", name: "Barbell Shrug", primaryMuscleIDs: ["trapezius"], activityType: .strength, equipment: .barbell),
        // Arms
        Exercise(id: "barbell_curl", name: "Barbell Curl", primaryMuscleIDs: ["biceps_brachii"], activityType: .strength, equipment: .barbell),
        Exercise(id: "hammer_curl", name: "Hammer Curl", primaryMuscleIDs: ["biceps_brachii", "forearm_flexors"], activityType: .strength, equipment: .dumbbell),
        Exercise(id: "tricep_pushdown", name: "Triceps Pushdown", primaryMuscleIDs: ["triceps_brachii"], activityType: .strength, equipment: .cable),
        Exercise(id: "dips", name: "Dips", primaryMuscleIDs: ["triceps_brachii", "pectoralis_major"], activityType: .strength, equipment: .bodyweight),
        Exercise(id: "wrist_curl", name: "Wrist Curl", primaryMuscleIDs: ["forearm_flexors"], activityType: .strength, equipment: .dumbbell),
        // Core
        Exercise(id: "plank", name: "Plank", primaryMuscleIDs: ["rectus_abdominis"], activityType: .strength, equipment: .bodyweight),
        Exercise(id: "hanging_leg_raise", name: "Hanging Leg Raise", primaryMuscleIDs: ["rectus_abdominis"], activityType: .strength, equipment: .bodyweight),
        // Legs
        Exercise(id: "back_squat", name: "Back Squat", primaryMuscleIDs: ["quadriceps", "gluteus_maximus"], activityType: .strength, equipment: .barbell),
        Exercise(id: "leg_press", name: "Leg Press", primaryMuscleIDs: ["quadriceps"], activityType: .strength, equipment: .machine),
        Exercise(id: "romanian_deadlift", name: "Romanian Deadlift", primaryMuscleIDs: ["hamstrings", "gluteus_maximus"], activityType: .strength, equipment: .barbell),
        Exercise(id: "leg_curl", name: "Leg Curl", primaryMuscleIDs: ["hamstrings"], activityType: .strength, equipment: .machine),
        Exercise(id: "hip_thrust", name: "Hip Thrust", primaryMuscleIDs: ["gluteus_maximus"], activityType: .strength, equipment: .barbell),
        Exercise(id: "calf_raise", name: "Standing Calf Raise", primaryMuscleIDs: ["gastrocnemius"], activityType: .strength, equipment: .machine),
    ]

    private static let exercisesByID: [String: Exercise] =
        Dictionary(uniqueKeysWithValues: exercises.map { ($0.id, $0) })

    static func exercise(id: String) -> Exercise? { exercisesByID[id] }

    static func exercises(forMuscle muscleID: String) -> [Exercise] {
        exercises.filter { $0.primaryMuscleIDs.contains(muscleID) }
    }

    // MARK: - Muscles

    static let muscles: [Muscle] = [
        Muscle(id: "pectoralis_major", name: "Chest (Pectoralis Major)", group: .chest, region: .front,
               nodeName: "pectoralis_major",
               summary: "The large fan-shaped chest muscle that drives pressing and bringing the arms across the body.",
               exerciseIDs: ["bench_press", "incline_db_press", "push_up", "dips"]),
        Muscle(id: "deltoids", name: "Shoulders (Deltoids)", group: .shoulders, region: .front,
               nodeName: "deltoids",
               summary: "The rounded shoulder muscle that raises the arm in every direction.",
               exerciseIDs: ["overhead_press", "lateral_raise"]),
        Muscle(id: "biceps_brachii", name: "Biceps", group: .biceps, region: .front,
               nodeName: "biceps_brachii",
               summary: "Front-of-arm muscle that flexes the elbow and supinates the forearm.",
               exerciseIDs: ["barbell_curl", "hammer_curl", "pull_up"]),
        Muscle(id: "triceps_brachii", name: "Triceps", group: .triceps, region: .back,
               nodeName: "triceps_brachii",
               summary: "Back-of-arm muscle making up most of the upper arm; extends the elbow.",
               exerciseIDs: ["tricep_pushdown", "dips"]),
        Muscle(id: "forearm_flexors", name: "Forearms", group: .forearms, region: .front,
               nodeName: "forearm_flexors",
               summary: "Grip and wrist muscles that drive carrying and holding strength.",
               exerciseIDs: ["wrist_curl", "hammer_curl"]),
        Muscle(id: "rectus_abdominis", name: "Abs (Rectus Abdominis)", group: .abs, region: .front,
               nodeName: "rectus_abdominis",
               summary: "The 'six-pack' muscle that flexes the trunk and stabilizes the core.",
               exerciseIDs: ["plank", "hanging_leg_raise"]),
        Muscle(id: "quadriceps", name: "Quads (Quadriceps)", group: .quads, region: .front,
               nodeName: "quadriceps",
               summary: "Four front-thigh muscles that extend the knee — key for squatting and climbing.",
               exerciseIDs: ["back_squat", "leg_press"]),
        Muscle(id: "latissimus_dorsi", name: "Back (Latissimus Dorsi)", group: .back, region: .back,
               nodeName: "latissimus_dorsi",
               summary: "The broad 'wings' of the back that pull the arms down and back.",
               exerciseIDs: ["pull_up", "barbell_row", "lat_pulldown", "deadlift"]),
        Muscle(id: "trapezius", name: "Traps (Trapezius)", group: .back, region: .back,
               nodeName: "trapezius",
               summary: "Upper-back/neck muscle that shrugs and stabilizes the shoulder blades.",
               exerciseIDs: ["shrug", "barbell_row"]),
        Muscle(id: "erector_spinae", name: "Lower Back (Erector Spinae)", group: .back, region: .back,
               nodeName: "erector_spinae",
               summary: "Spinal muscles that extend and stabilize the back under load.",
               exerciseIDs: ["deadlift"]),
        Muscle(id: "gluteus_maximus", name: "Glutes (Gluteus Maximus)", group: .glutes, region: .back,
               nodeName: "gluteus_maximus",
               summary: "The body's most powerful muscle; drives hip extension for lifting and climbing.",
               exerciseIDs: ["hip_thrust", "back_squat", "romanian_deadlift", "deadlift"]),
        Muscle(id: "hamstrings", name: "Hamstrings", group: .hamstrings, region: .back,
               nodeName: "hamstrings",
               summary: "Back-of-thigh muscles that flex the knee and extend the hip.",
               exerciseIDs: ["romanian_deadlift", "leg_curl"]),
        Muscle(id: "gastrocnemius", name: "Calves (Gastrocnemius)", group: .calves, region: .back,
               nodeName: "gastrocnemius",
               summary: "Lower-leg muscle that points the foot — vital for hiking and climbing.",
               exerciseIDs: ["calf_raise"]),
    ]

    private static let musclesByID: [String: Muscle] =
        Dictionary(uniqueKeysWithValues: muscles.map { ($0.id, $0) })

    static func muscle(id: String) -> Muscle? { musclesByID[id] }

    static func muscle(forNodeName nodeName: String) -> Muscle? {
        muscles.first { $0.nodeName == nodeName }
    }

    static func muscles(in group: MuscleGroup) -> [Muscle] {
        muscles.filter { $0.group == group }
    }

    /// The muscle group an exercise primarily trains (first primary muscle's group).
    static func primaryGroup(forExercise exerciseID: String) -> MuscleGroup? {
        guard let firstMuscleID = exercise(id: exerciseID)?.primaryMuscleIDs.first else { return nil }
        return muscle(id: firstMuscleID)?.group
    }

    static func displayName(forExercise exerciseID: String) -> String {
        exercise(id: exerciseID)?.name ?? exerciseID
    }
}
