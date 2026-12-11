import XCTest
@testable import Nano04DnDice

@MainActor
final class CharacterSheetTests: XCTestCase {

    func testSlotsSurviveMissingOrShortArray() {
        let character = PlayerCharacter(name: "A")
        character.spellSlots = nil
        character.setSpellSlotTotal(3, level: 9)
        XCTAssertEqual(character.spellSlots?.count, 9)

        character.spellSlots = [SpellSlotStatus(total: 2, used: 2)]
        character.setSpellSlotTotal(1, level: 1)
        XCTAssertEqual(character.spellSlots?[0].used, 1)

        character.toggleSpellSlot(level: 5, index: 0) // no slots at this level
        XCTAssertEqual(character.spellSlots?[4].used, 0)
    }

    func testToggleSpendsAndRecoversASlot() {
        let character = PlayerCharacter(name: "A")
        character.setSpellSlotTotal(2, level: 1)
        character.toggleSpellSlot(level: 1, index: 0)
        XCTAssertEqual(character.spellSlot(level: 1).used, 1)
        character.toggleSpellSlot(level: 1, index: 0)
        XCTAssertEqual(character.spellSlot(level: 1).used, 0)
    }
}
