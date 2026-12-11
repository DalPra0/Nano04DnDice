import XCTest
import PDFKit
@testable import Nano04DnDice

@MainActor
final class PDFTests: XCTestCase {

    private func text(of character: PlayerCharacter) throws -> (pages: Int, text: String) {
        let url = try XCTUnwrap(PDFManager.shared.generateCharacterPDF(character: character))
        let document = try XCTUnwrap(PDFDocument(url: url))
        return (document.pageCount, try XCTUnwrap(document.string))
    }

    func testPDFListsInitiativeAttacksAndSpells() throws {
        let c = PlayerCharacter(name: "A", dexterity: 14)
        c.upsert(CharacterAttack(name: "Longsword"))
        c.upsert(CharacterSpell(name: "Fire Bolt", level: 0))
        let pdf = try text(of: c)
        for expected in ["Initiative", "+2", "Longsword", "Fire Bolt"] { XCTAssertTrue(pdf.text.contains(expected), expected) }
    }

    func testPDFInitiativeAddsDexterityModifier() throws {
        // "+2" alone would match the DEX box, so use a total no ability box shows
        let c = PlayerCharacter(name: "C", dexterity: 14)
        c.initiative = 3
        XCTAssertTrue(try text(of: c).text.contains("+5"))
    }

    func testNameWithPathCharactersStillExports() throws {
        for name in ["Half/Orc", "../escape"] {
            let url = try XCTUnwrap(PDFManager.shared.generateCharacterPDF(character: PlayerCharacter(name: name)), name)
            XCTAssertEqual(url.deletingLastPathComponent().standardizedFileURL,
                           FileManager.default.temporaryDirectory.standardizedFileURL, name)
        }
    }

    func testLongListsContinueOnANewPage() throws {
        let c = PlayerCharacter(name: "B")
        for i in 1...60 { c.upsert(CharacterSpell(name: "Spell number \(i)", level: 1)) }
        let pdf = try text(of: c)
        XCTAssertGreaterThan(pdf.pages, 1)
        XCTAssertTrue(pdf.text.contains("Spell number 60"))
    }
}
