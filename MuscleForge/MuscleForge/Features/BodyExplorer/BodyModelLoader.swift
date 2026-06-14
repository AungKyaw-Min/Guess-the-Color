import SceneKit
import UIKit

/// Provides the 3D scene for the Body Explorer.
///
/// MVP: a stylized body built from SceneKit primitives, with one node **named after each
/// muscle's `nodeName`** so taps map back to a `Muscle`. To use a real rigged model, return
/// `SCNScene(named:)` here — see `docs/3D_MODEL_GUIDE.md`.
enum BodyModelLoader {

    static func loadScene() -> SCNScene {
        // To swap in a real asset:
        // if let scene = SCNScene(named: "AnatomyBody.scn") { return scene }
        return proceduralPlaceholderScene()
    }

    /// Approximate anatomical positions (x right, y up, z forward) and sizes for each muscle.
    private struct Placement { let position: SCNVector3; let size: SCNVector3 }

    private static let placements: [String: Placement] = [
        "trapezius":        Placement(position: SCNVector3(0,    1.55, -0.10), size: SCNVector3(0.40, 0.18, 0.12)),
        "deltoids":         Placement(position: SCNVector3(0,    1.45,  0.00), size: SCNVector3(0.62, 0.16, 0.20)),
        "pectoralis_major": Placement(position: SCNVector3(0,    1.32,  0.16), size: SCNVector3(0.42, 0.22, 0.10)),
        "latissimus_dorsi": Placement(position: SCNVector3(0,    1.20, -0.16), size: SCNVector3(0.46, 0.34, 0.10)),
        "biceps_brachii":   Placement(position: SCNVector3(0.42, 1.22,  0.05), size: SCNVector3(0.12, 0.28, 0.12)),
        "triceps_brachii":  Placement(position: SCNVector3(-0.42, 1.22, -0.05), size: SCNVector3(0.12, 0.28, 0.12)),
        "forearm_flexors":  Placement(position: SCNVector3(0.46, 0.92,  0.04), size: SCNVector3(0.10, 0.30, 0.10)),
        "rectus_abdominis": Placement(position: SCNVector3(0,    1.02,  0.15), size: SCNVector3(0.26, 0.34, 0.08)),
        "erector_spinae":   Placement(position: SCNVector3(0,    1.02, -0.15), size: SCNVector3(0.24, 0.34, 0.08)),
        "gluteus_maximus":  Placement(position: SCNVector3(0,    0.74, -0.14), size: SCNVector3(0.36, 0.22, 0.14)),
        "quadriceps":       Placement(position: SCNVector3(0.14, 0.52,  0.08), size: SCNVector3(0.16, 0.40, 0.14)),
        "hamstrings":       Placement(position: SCNVector3(0.14, 0.52, -0.08), size: SCNVector3(0.16, 0.40, 0.12)),
        "gastrocnemius":    Placement(position: SCNVector3(0.13, 0.16, -0.04), size: SCNVector3(0.12, 0.26, 0.12)),
    ]

    private static func proceduralPlaceholderScene() -> SCNScene {
        let scene = SCNScene()
        let root = SCNNode()
        root.name = "body_root"

        // Neutral "skeleton" for visual context (not selectable).
        addStructure(to: root)

        // One selectable node per muscle.
        for muscle in MuscleCatalog.muscles {
            guard let placement = placements[muscle.nodeName] else { continue }
            let box = SCNBox(width: CGFloat(placement.size.x),
                             height: CGFloat(placement.size.y),
                             length: CGFloat(placement.size.z),
                             chamferRadius: 0.04)
            let material = SCNMaterial()
            material.diffuse.contents = muscleColor(for: muscle.group)
            material.emission.contents = UIColor.black   // toggled on selection
            box.materials = [material]

            let node = SCNNode(geometry: box)
            node.name = muscle.nodeName            // <-- tap maps back to muscle by this name
            node.position = placement.position
            root.addChildNode(node)
        }

        scene.rootNode.addChildNode(root)

        // Lighting.
        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = 600
        scene.rootNode.addChildNode(ambient)

        let omni = SCNNode()
        omni.light = SCNLight()
        omni.light?.type = .omni
        omni.light?.intensity = 800
        omni.position = SCNVector3(2, 3, 3)
        scene.rootNode.addChildNode(omni)

        // Camera framing the body.
        let camera = SCNNode()
        camera.camera = SCNCamera()
        camera.position = SCNVector3(0, 0.9, 3.4)
        camera.look(at: SCNVector3(0, 0.9, 0))
        scene.rootNode.addChildNode(camera)

        return scene
    }

    /// Non-selectable head/limb/torso shapes that give the muscles spatial context.
    private static func addStructure(to root: SCNNode) {
        func add(_ geometry: SCNGeometry, at position: SCNVector3) {
            let material = SCNMaterial()
            material.diffuse.contents = UIColor(white: 0.82, alpha: 1)
            geometry.materials = [material]
            let node = SCNNode(geometry: geometry)
            node.position = position
            node.name = "structure"   // ignored by selection
            root.addChildNode(node)
        }
        add(SCNSphere(radius: 0.16), at: SCNVector3(0, 1.72, 0))                                  // head
        add(SCNCapsule(capRadius: 0.20, height: 0.70), at: SCNVector3(0, 1.15, 0))               // torso
        add(SCNCapsule(capRadius: 0.07, height: 0.80), at: SCNVector3(0.10, 0.45, 0))            // right leg
        add(SCNCapsule(capRadius: 0.07, height: 0.80), at: SCNVector3(-0.10, 0.45, 0))           // left leg
    }

    static func muscleColor(for group: MuscleGroup) -> UIColor {
        switch group {
        case .chest:      return UIColor.systemRed
        case .back:       return UIColor.systemBlue
        case .shoulders:  return UIColor.systemOrange
        case .biceps:     return UIColor.systemPurple
        case .triceps:    return UIColor.systemIndigo
        case .forearms:   return UIColor.systemTeal
        case .abs:        return UIColor.systemYellow
        case .quads:      return UIColor.systemGreen
        case .hamstrings: return UIColor.systemMint
        case .glutes:     return UIColor.systemPink
        case .calves:     return UIColor.systemBrown
        case .fullBody:   return UIColor.systemGray
        }
    }
}
