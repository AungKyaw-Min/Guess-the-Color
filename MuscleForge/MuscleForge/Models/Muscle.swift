import Foundation

/// A selectable muscle in the 3D Body Explorer and catalog.
///
/// `nodeName` is the name of the corresponding node in the SceneKit model, which lets us map
/// a tapped 3D node back to a muscle. See `docs/3D_MODEL_GUIDE.md`.
struct Muscle: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let group: MuscleGroup
    let region: BodyRegion
    let nodeName: String
    let summary: String
    /// IDs of catalog exercises that primarily train this muscle.
    let exerciseIDs: [String]
}
