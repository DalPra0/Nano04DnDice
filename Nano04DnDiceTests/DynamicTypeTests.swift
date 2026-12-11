import XCTest
import SwiftUI
@testable import Nano04DnDice

@MainActor
final class DynamicTypeTests: XCTestCase {

    private func height(of font: Font, at size: DynamicTypeSize) -> CGFloat {
        let renderer = ImageRenderer(content: Text("Dice").font(font).dynamicTypeSize(size))
        return renderer.uiImage?.size.height ?? 0
    }

    func testDesignSystemFontsGrowWithDynamicType() {
        let normal = height(of: DesignSystem.Typography.body, at: .large)
        XCTAssertGreaterThan(height(of: DesignSystem.Typography.body, at: .accessibility3), normal * 1.4)
        XCTAssertGreaterThan(height(of: .custom("PlayfairDisplay-Regular", size: 16), at: .accessibility3), normal * 1.4)
    }
}
