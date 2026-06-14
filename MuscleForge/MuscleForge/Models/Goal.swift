import Foundation

/// A user goal, e.g. "Reach a 100 lb bench press".
struct Goal: Identifiable, Hashable {
    let id: UUID
    let title: String
    let exerciseID: String?
    let targetValue: Double
    let currentValue: Double
    let unit: String

    init(id: UUID = UUID(), title: String, exerciseID: String? = nil,
         targetValue: Double, currentValue: Double, unit: String) {
        self.id = id
        self.title = title
        self.exerciseID = exerciseID
        self.targetValue = targetValue
        self.currentValue = currentValue
        self.unit = unit
    }

    /// Progress in 0...1.
    var progress: Double {
        guard targetValue > 0 else { return 0 }
        return min(1, max(0, currentValue / targetValue))
    }
}
