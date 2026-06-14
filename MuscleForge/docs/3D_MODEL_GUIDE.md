# 🧍 3D Model Integration Guide

MuscleForge ships with a **procedural placeholder body** so the 3D Body Explorer is fully
interactive today. This guide explains how to swap in a real, rigged anatomy model without
touching the UI.

## How selection works

The Body Explorer maps a tapped 3D node back to a `Muscle` using the node's **name**. Every
muscle in the catalog (`Resources/MuscleCatalog.swift`) has a `nodeName`. As long as your
model's geometry nodes are named to match, tap-to-select, highlighting, and the detail sheet
all keep working.

```swift
// MuscleCatalog.swift (excerpt)
Muscle(id: "pectoralis_major", name: "Chest", group: .chest,
       region: .front, nodeName: "pectoralis_major", ...)
```

## Where the model is loaded

`Features/BodyExplorer/BodyModelLoader.swift` is the single source of truth:

```swift
enum BodyModelLoader {
    static func loadScene() -> SCNScene {
        // MVP: procedural placeholder.
        // To use a real asset, return SCNScene(named: "AnatomyBody.scn")!
    }
}
```

## Steps to add a real asset

1. **Obtain a rigged model.** Export an `.scn` (SceneKit) or `.usdz` body with **separate,
   named nodes per muscle** (or per muscle group). Recommended sources: a licensed
   anatomy model, or a Blender export. Keep poly count reasonable for mobile (< ~150k tris).
2. **Name the nodes** to match each `Muscle.nodeName` in the catalog. In Blender/Xcode's
   Scene Editor, rename each mesh object accordingly.
3. **Add the file** to `MuscleForge/Resources/` and ensure it's in the app target (XcodeGen
   picks up `Resources/` automatically — re-run `xcodegen generate`).
4. **Point the loader at it:**
   ```swift
   static func loadScene() -> SCNScene {
       guard let scene = SCNScene(named: "AnatomyBody.scn") else {
           return proceduralPlaceholderScene()   // safe fallback
       }
       return scene
   }
   ```
5. **(Optional) materials for highlighting.** The explorer sets a node's
   `geometry?.firstMaterial?.emission` to highlight a selection. Make sure each muscle node
   has its own material instance so highlighting one doesn't highlight others.

## Front/back & regions

Each `Muscle` has a `region` (`.front` / `.back`). With a real model you can add a
front/back toggle that rotates the camera 180° and/or filters selectable nodes by region.
The placeholder already exposes both via free rotation.

## Tips
- Keep the model centered at the origin with feet near `y = 0` so the camera framing in
  `BodySceneView` works unchanged.
- Use **low-overdraw materials**; anatomy models often have overlapping layers.
- Test hit-testing on a device — thin muscle meshes can be hard to tap; consider invisible
  enlarged "tap proxy" nodes named the same as the visible muscle.
