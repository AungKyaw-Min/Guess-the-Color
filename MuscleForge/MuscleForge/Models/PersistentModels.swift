import Foundation
import SwiftData

/// The single local user profile.
@Model
final class UserProfile {
    var id: UUID
    var displayName: String
    var totalXP: Int
    var createdAt: Date
    var lastActiveDate: Date?
    var preferredUnit: String   // "lb" or "kg"

    @Relationship(deleteRule: .cascade)
    var earnedBadges: [EarnedBadge]

    init(id: UUID = UUID(),
         displayName: String = "Athlete",
         totalXP: Int = 0,
         createdAt: Date = .now,
         lastActiveDate: Date? = nil,
         preferredUnit: String = "lb") {
        self.id = id
        self.displayName = displayName
        self.totalXP = totalXP
        self.createdAt = createdAt
        self.lastActiveDate = lastActiveDate
        self.preferredUnit = preferredUnit
        self.earnedBadges = []
    }
}

/// A strength-training session made of sets.
@Model
final class WorkoutSession {
    var id: UUID
    var date: Date
    var notes: String

    @Relationship(deleteRule: .cascade, inverse: \SetEntry.session)
    var sets: [SetEntry]

    init(id: UUID = UUID(), date: Date = .now, notes: String = "", sets: [SetEntry] = []) {
        self.id = id
        self.date = date
        self.notes = notes
        self.sets = sets
    }

    var totalVolume: Double {
        sets.reduce(0) { $0 + $1.volume }
    }
}

/// One set within a `WorkoutSession`.
@Model
final class SetEntry {
    var id: UUID
    var exerciseID: String
    var weight: Double
    var reps: Int
    var rpe: Double?
    var session: WorkoutSession?

    init(id: UUID = UUID(), exerciseID: String, weight: Double, reps: Int, rpe: Double? = nil) {
        self.id = id
        self.exerciseID = exerciseID
        self.weight = weight
        self.reps = reps
        self.rpe = rpe
    }

    var volume: Double { weight * Double(reps) }
}

/// A non-strength activity: yoga, hiking, climbing or cardio.
@Model
final class ActivitySession {
    var id: UUID
    var date: Date
    var typeRaw: String
    var durationMinutes: Double
    var distanceKm: Double?
    var elevationGainM: Double?
    var detail: String

    init(id: UUID = UUID(),
         date: Date = .now,
         type: ActivityType,
         durationMinutes: Double,
         distanceKm: Double? = nil,
         elevationGainM: Double? = nil,
         detail: String = "") {
        self.id = id
        self.date = date
        self.typeRaw = type.rawValue
        self.durationMinutes = durationMinutes
        self.distanceKm = distanceKm
        self.elevationGainM = elevationGainM
        self.detail = detail
    }

    var type: ActivityType {
        ActivityType(rawValue: typeRaw) ?? .cardio
    }
}

/// A personal record for a given exercise.
@Model
final class PersonalRecord {
    var id: UUID
    var exerciseID: String
    var bestWeight: Double
    var bestEstimated1RM: Double
    var achievedOn: Date

    init(id: UUID = UUID(), exerciseID: String, bestWeight: Double,
         bestEstimated1RM: Double, achievedOn: Date = .now) {
        self.id = id
        self.exerciseID = exerciseID
        self.bestWeight = bestWeight
        self.bestEstimated1RM = bestEstimated1RM
        self.achievedOn = achievedOn
    }
}

/// A badge the user has earned.
@Model
final class EarnedBadge {
    var id: UUID
    var badgeID: String
    var earnedOn: Date

    init(id: UUID = UUID(), badgeID: String, earnedOn: Date = .now) {
        self.id = id
        self.badgeID = badgeID
        self.earnedOn = earnedOn
    }
}
