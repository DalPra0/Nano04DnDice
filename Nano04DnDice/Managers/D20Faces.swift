import simd

/// Which number is on each face of `D20.usdz`, measured from the model and its texture.
enum D20Faces {
    /// Outward normal of each face in mesh space; index 0 is face 1.
    static let normals: [SIMD3<Float>] = [
        [-0.3035,  0.1876,  0.9342], [-0.7947, -0.1876,  0.5773], [ 0.6071, -0.7947,  0],      [ 0.4911,  0.7947,  0.3568],
        [-0.3035,  0.1876, -0.9342], [-0.1876,  0.7947, -0.5773], [ 0.7947,  0.1876, -0.5773], [-0.4911, -0.7947,  0.3568],
        [-0.4911, -0.7947, -0.3568], [ 0.1876, -0.7947, -0.5773], [-0.1876,  0.7947,  0.5773], [ 0.9822, -0.1876,  0],
        [-0.9822,  0.1876,  0],      [ 0.1876, -0.7947,  0.5773], [-0.6071,  0.7947,  0],      [ 0.7947,  0.1876,  0.5773],
        [-0.7947, -0.1876, -0.5773], [ 0.3035, -0.1876,  0.9342], [ 0.3035, -0.1876, -0.9342], [ 0.4911,  0.7947, -0.3568]
    ]

    /// The face pointing up for a die with this world orientation.
    static func value(for orientation: simd_quatf) -> Int {
        let heights = normals.map { orientation.act($0).y }
        return heights.indices.max { heights[$0] < heights[$1] }! + 1
    }
}
