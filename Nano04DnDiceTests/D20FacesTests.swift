import XCTest
import RealityKit
import simd
@testable import Nano04DnDice

@MainActor
final class D20FacesTests: XCTestCase {

    func testFaceTurnedUpIsTheValueRead() {
        XCTAssertEqual(D20Faces.normals.count, 20)
        for n in 1...20 {
            let turn = simd_quatf(from: simd_normalize(D20Faces.normals[n - 1]), to: [0, 1, 0])
            XCTAssertEqual(D20Faces.value(for: turn), n)
        }
    }

    /// The table must describe the model that is actually shown.
    func testTableMatchesTheTrianglesOfTheUsdzModel() throws {
        func find(in entity: Entity) -> ModelEntity? {
            if let model = entity as? ModelEntity, model.model != nil { return model }
            return entity.children.lazy.compactMap { find(in: $0) }.first
        }
        let url = try XCTUnwrap(Bundle.main.url(forResource: "D20", withExtension: "usdz"))
        let dice = try XCTUnwrap(find(in: try Entity.load(contentsOf: url)))
        let contents = try XCTUnwrap(dice.model).mesh.contents

        var faces: [SIMD3<Float>] = []
        for instance in contents.instances {
            let model = try XCTUnwrap(contents.models[instance.model])
            for part in model.parts {
                let points = part.positions.elements.map { p -> SIMD3<Float> in
                    let moved = instance.transform * SIMD4(p, 1)
                    return [moved.x, moved.y, moved.z]
                }
                let indices = try XCTUnwrap(part.triangleIndices).elements.map(Int.init)
                for i in stride(from: 0, to: indices.count, by: 3) {
                    let (a, b, c) = (points[indices[i]], points[indices[i + 1]], points[indices[i + 2]])
                    faces.append(simd_normalize(simd_cross(b - a, c - a)))
                }
            }
        }
        XCTAssertEqual(faces.count, 20)

        var matched = Set<Int>()
        for face in faces {
            let match = D20Faces.normals.indices.first { simd_dot(simd_normalize(D20Faces.normals[$0]), face) > 0.99 }
            XCTAssertNotNil(match, "no entry for triangle normal \(face)")
            if let match { matched.insert(match) }
        }
        XCTAssertEqual(matched.count, 20)
    }
}
