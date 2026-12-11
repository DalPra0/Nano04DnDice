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

    func testDiceNotation() {
        XCTAssertEqual(DiceNotation("2d6")?.quantity, 2)
        XCTAssertEqual(DiceNotation(" 1D8 ")?.sides, 8)
        for bad in ["", "d8", "1d", "abc", "0d6", "100d1000", "1d1", "1d6d6", "21d6"] {
            XCTAssertNil(DiceNotation(bad), bad)
        }
    }

    func testUpsertEditsInPlace() {
        let character = PlayerCharacter(name: "A")
        var attack = CharacterAttack(name: "Longsword")
        character.upsert(attack)
        attack.name = "Axe"
        character.upsert(attack)
        XCTAssertEqual(character.attacks?.map(\.name), ["Axe"])
        character.removeAttack(id: attack.id)
        XCTAssertEqual(character.attacks?.count, 0)

        var spell = CharacterSpell(name: "Light", level: 0)
        character.upsert(spell)
        spell.level = 1
        character.upsert(spell)
        XCTAssertEqual(character.spells?.map(\.level), [1])
        character.removeSpell(id: spell.id)
        XCTAssertEqual(character.spells?.count, 0)

        let trait = CharacterTrait(name: "Darkvision", descriptionText: "")
        character.traits = nil
        character.upsert(trait)
        XCTAssertEqual(character.traits?.count, 1)
        character.removeTrait(id: trait.id)
        XCTAssertEqual(character.traits?.count, 0)
    }

    func testDamageTotalIncludesBonus() throws {
        let history = DiceRollHistoryManager(defaults: makeDefaults())
        let viewModel = DiceRollerViewModel(history: history, shared: nil)
        viewModel.rollDamage(try XCTUnwrap(DiceNotation("2d6")), bonus: 3)
        let roll = try XCTUnwrap(viewModel.multipleDiceResult)
        XCTAssertEqual(roll.total, roll.results.reduce(0, +) + 3)
        XCTAssertEqual(roll.average, Double(roll.results.reduce(0, +)) / 2)
        XCTAssertEqual(roll.displayName, "2D6+3")
        XCTAssertTrue(viewModel.navigation.showMultipleDice)
        XCTAssertEqual(history.history.count, 2)
    }
}
