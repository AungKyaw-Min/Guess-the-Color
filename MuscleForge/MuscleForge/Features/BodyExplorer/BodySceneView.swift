import SwiftUI
import SceneKit

/// SwiftUI wrapper around an `SCNView`. SceneKit's built-in camera control provides full
/// 360° orbit (pan) and pinch-to-zoom; a tap gesture performs muscle selection via hit-test.
struct BodySceneView: UIViewRepresentable {
    /// The currently selected muscle node name (drives highlighting).
    @Binding var selectedNodeName: String?
    /// Called with the muscle whose node was tapped.
    var onSelect: (Muscle) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = BodyModelLoader.loadScene()
        view.allowsCameraControl = true          // orbit (360°) + pinch zoom
        view.autoenablesDefaultLighting = false
        view.backgroundColor = .clear
        view.antialiasingMode = .multisampling2X

        let tap = UITapGestureRecognizer(target: context.coordinator,
                                         action: #selector(Coordinator.handleTap(_:)))
        view.addGestureRecognizer(tap)
        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        context.coordinator.applyHighlight(selectedNodeName, in: view)
    }

    final class Coordinator: NSObject {
        let parent: BodySceneView

        init(_ parent: BodySceneView) { self.parent = parent }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = gesture.view as? SCNView else { return }
            let point = gesture.location(in: view)
            let hits = view.hitTest(point, options: [SCNHitTestOption.searchMode: SCNHitTestSearchMode.all.rawValue])
            for hit in hits {
                if let name = hit.node.name, let muscle = MuscleCatalog.muscle(forNodeName: name) {
                    parent.selectedNodeName = name
                    parent.onSelect(muscle)
                    return
                }
            }
        }

        /// Highlight the selected muscle node by raising its emission; reset others.
        func applyHighlight(_ selected: String?, in view: SCNView) {
            guard let root = view.scene?.rootNode else { return }
            root.enumerateChildNodes { node, _ in
                guard let name = node.name, MuscleCatalog.muscle(forNodeName: name) != nil else { return }
                let isSelected = (name == selected)
                node.geometry?.firstMaterial?.emission.contents =
                    isSelected ? UIColor.white.withAlphaComponent(0.6) : UIColor.black
                let scale: Float = isSelected ? 1.18 : 1.0
                node.scale = SCNVector3(scale, scale, scale)
            }
        }
    }
}
