import XCTest
import SwiftUI
@testable import Nano04DnDice

final class RulesTests: XCTestCase {

    func testModifierRoundsDown() {
        for (score, expected) in [(1, -5), (7, -2), (8, -1), (9, -1), (10, 0), (11, 0), (30, 10)] {
            XCTAssertEqual(PlayerCharacter.modifier(for: score), expected, "score \(score)")
        }
    }

    func testShortRestNeverRemovesHitPoints() {
        let character = PlayerCharacter(name: "A", hitPoints: 5, maxHitPoints: 10)
        character.shortRest(healing: -3)
        XCTAssertEqual(character.hitPoints, 5)
    }

    @MainActor
    func testAdvantageReportsTheDiscardedDie() {
        XCTAssertTrue(DiceRollerViewModel.resolve(17, 3, mode: .blessed) == (17, 3))
        XCTAssertTrue(DiceRollerViewModel.resolve(3, 17, mode: .blessed) == (17, 3))
        XCTAssertTrue(DiceRollerViewModel.resolve(17, 3, mode: .cursed) == (3, 17))
        XCTAssertTrue(DiceRollerViewModel.resolve(9, 9, mode: .blessed) == (9, 9))
    }
    
    func testTextOnAccentFollowsAccentBrightness() {
        var theme = PresetThemes.classic
        theme.accentColor = CodableColor(color: Color(hex: "#FFD700")!)
        XCTAssertEqual(theme.onAccent, .black)
        theme.accentColor = CodableColor(color: Color(hex: "#800080")!)
        XCTAssertEqual(theme.onAccent, .white)
    }

    func testColorSchemeFollowsThemeBackground() {
        XCTAssertEqual(PresetThemes.classic.colorScheme, .dark)
        XCTAssertEqual(PresetThemes.light.colorScheme, .light)
    }
}
