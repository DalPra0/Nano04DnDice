import XCTest
@testable import Nano04DnDice

extension XCTestCase {
    /// Isolated, empty defaults: tests must never touch the app's data
    func makeDefaults() -> UserDefaults {
        let name = "tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        addTeardownBlock { defaults.removePersistentDomain(forName: name) }
        return defaults
    }
}

final class UpgradeFromV1Tests: XCTestCase {

    // A theme exactly as version 1.0 (commit 3f3f26f) encoded it
    private let v1ThemeJSON = """
    {"id":"6F1B2C3D-0000-4000-8000-000000000001","name":"Meu Tema",
    "diceFaceColor":{"red":0.1,"green":0.2,"blue":0.3,"opacity":1},
    "diceBorderColor":{"red":1,"green":0.84,"blue":0,"opacity":1},
    "diceNumberColor":{"red":0,"green":0,"blue":0,"opacity":1},
    "backgroundColor":{"red":0,"green":0,"blue":0,"opacity":1},
    "accentColor":{"red":1,"green":0.84,"blue":0,"opacity":1},
    "backgroundType":"solid","diceTexture":"metallic","fontName":"PlayfairDisplay-Regular",
    "glowIntensity":0.3,"shadowEnabled":true,"particlesEnabled":false,"proficiencyBonus":3}
    """

    func testThemeSavedByV1IsStillCurrentAfterUpgrade() {
        let defaults = makeDefaults()
        defaults.set(Data(v1ThemeJSON.utf8), forKey: "currentTheme")
        defaults.set(Data("[\(v1ThemeJSON)]".utf8), forKey: "savedThemes")

        let manager = ThemeManager(defaults: defaults)

        XCTAssertEqual(manager.currentTheme.name, "Meu Tema")
        XCTAssertEqual(manager.currentTheme.diceTexture, .metallic)
        XCTAssertEqual(manager.savedThemes.map(\.name), ["Meu Tema"])
    }

    func testV1ClassicThemeIsRenamedWithoutDuplicating() {
        let defaults = makeDefaults()
        let classic = v1ThemeJSON.replacingOccurrences(of: "Meu Tema", with: "Classic D&D")
        defaults.set(Data(classic.utf8), forKey: "currentTheme")
        defaults.set(Data("[\(classic)]".utf8), forKey: "savedThemes")

        let manager = ThemeManager(defaults: defaults)
        manager.loadPresetThemes()

        XCTAssertEqual(manager.currentTheme.name, "Classic")
        XCTAssertEqual(manager.savedThemes.filter { $0.name.hasPrefix("Classic") }.map(\.name), ["Classic"])
    }

    func testHistoryUsesInjectedDefaults() {
        let defaults = makeDefaults()

        DiceRollHistoryManager(defaults: defaults).addRoll(DiceRollEntry(diceType: .d20, result: 7))

        XCTAssertEqual(DiceRollHistoryManager(defaults: defaults).history.map(\.result), [7])
    }
}
