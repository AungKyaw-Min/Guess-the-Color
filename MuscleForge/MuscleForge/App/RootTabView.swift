import SwiftUI
import SwiftData

/// Top-level tab navigation. Builds the shared `TrainingStore` from the SwiftData context and
/// passes it down via the environment.
struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var store: TrainingStore?

    var body: some View {
        Group {
            if let store {
                TabView {
                    DashboardView()
                        .tabItem { Label("Home", systemImage: "house.fill") }

                    BodyExplorerView()
                        .tabItem { Label("Body", systemImage: "figure.arms.open") }

                    ActivityLogView()
                        .tabItem { Label("Train", systemImage: "plus.circle.fill") }

                    ProgressDashboardView()
                        .tabItem { Label("Progress", systemImage: "chart.line.uptrend.xyaxis") }

                    ProfileView()
                        .tabItem { Label("You", systemImage: "person.fill") }
                }
                .environment(store)
            } else {
                ProgressView("Loading…")
                    .onAppear { store = TrainingStore(context: modelContext) }
            }
        }
    }
}
