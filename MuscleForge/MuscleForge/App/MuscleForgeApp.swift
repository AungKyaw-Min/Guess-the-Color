import SwiftUI
import SwiftData

@main
struct MuscleForgeApp: App {
    let container: ModelContainer

    init() {
        let container = PersistenceController.shared
        self.container = container
        // Seed demo data on first launch.
        MainActor.assumeIsolated {
            SampleData.seedIfNeeded(in: container.mainContext)
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .modelContainer(container)
        }
    }
}
