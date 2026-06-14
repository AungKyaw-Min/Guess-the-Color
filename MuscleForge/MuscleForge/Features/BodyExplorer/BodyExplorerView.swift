import SwiftUI

/// The 3D Body Explorer: rotate, zoom, and tap a muscle to see how to train it.
struct BodyExplorerView: View {
    @State private var selectedNodeName: String?
    @State private var selectedMuscle: Muscle?

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                LinearGradient(colors: [Color(.systemBackground), Color(.secondarySystemBackground)],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()

                BodySceneView(selectedNodeName: $selectedNodeName) { muscle in
                    selectedMuscle = muscle
                }
                .ignoresSafeArea(edges: .bottom)

                instructionBanner
                    .padding(.horizontal)
                    .padding(.top, 4)
            }
            .navigationTitle("Body Explorer")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedMuscle) { muscle in
                MuscleDetailView(muscle: muscle)
                    .presentationDetents([.medium, .large])
            }
        }
    }

    private var instructionBanner: some View {
        HStack(spacing: 12) {
            Label("Drag to rotate", systemImage: "rotate.3d")
            Divider().frame(height: 16)
            Label("Pinch to zoom", systemImage: "plus.magnifyingglass")
            Divider().frame(height: 16)
            Label("Tap a muscle", systemImage: "hand.tap")
        }
        .font(.caption2)
        .foregroundStyle(.secondary)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: Capsule())
    }
}

#Preview {
    BodyExplorerView()
}
