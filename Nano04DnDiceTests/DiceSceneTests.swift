import XCTest
@testable import Nano04DnDice

final class DiceSceneTests: XCTestCase {
    
    func testDiceSceneNeedsNoNetwork() throws {
        let html = try XCTUnwrap(Bundle.main.url(forResource: "ThreeJSScene", withExtension: "html"))
        
        XCTAssertFalse(try String(contentsOf: html, encoding: .utf8).contains("https://"))
        XCTAssertNotNil(Bundle.main.url(forResource: "three.min", withExtension: "js"))
    }
}
