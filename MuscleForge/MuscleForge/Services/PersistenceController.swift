import Foundation
import SwiftData

/// Owns the SwiftData `ModelContainer`. Provides a shared on-disk container for the app and
/// an in-memory container for previews and tests.
enum PersistenceController {

    /// All persisted model types.
    static let schemaTypes: [any PersistentModel.Type] = [
        UserProfile.self,
        WorkoutSession.self,
        SetEntry.self,
        ActivitySession.self,
        PersonalRecord.self,
        EarnedBadge.self,
    ]

    /// The app's shared, on-disk container.
    static let shared: ModelContainer = {
        makeContainer(inMemory: false)
    }()

    /// An in-memory container seeded with sample data, for SwiftUI previews and tests.
    @MainActor
    static let preview: ModelContainer = {
        let container = makeContainer(inMemory: true)
        SampleData.seedIfNeeded(in: container.mainContext, force: true)
        return container
    }()

    static func makeContainer(inMemory: Bool) -> ModelContainer {
        let schema = Schema(schemaTypes)
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }
}
