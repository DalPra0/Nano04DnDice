import XCTest
@testable import Nano04DnDice

@MainActor
final class AppGroupTests: XCTestCase {

    func testWidgetGetsTheNaturalDieSeparately() {
        let defaults = makeDefaults()
        AppGroup.recordRoll(total: 25, natural: 20, sides: 20, defaults: defaults)
        XCTAssertEqual(defaults.integer(forKey: "lastDiceResult"), 25)
        XCTAssertEqual(defaults.integer(forKey: "lastDiceNatural"), 20)
        XCTAssertEqual(defaults.string(forKey: "lastDiceType"), "D20")
    }

    func testPendingRollsAreTakenOnce() {
        let defaults = makeDefaults()
        AppGroup.addPending(PendingRoll(natural: 4, sides: 6, date: .now), defaults: defaults)
        XCTAssertEqual(AppGroup.takePending(defaults: defaults).map(\.natural), [4])
        XCTAssertTrue(AppGroup.takePending(defaults: defaults).isEmpty)
    }

    func testImportedRollsKeepTheirDateAndNewestFirst() {
        let history = DiceRollHistoryManager(defaults: makeDefaults())
        history.addRoll(DiceRollEntry(diceType: .d20, result: 11))
        let old = Date(timeIntervalSinceNow: -3600)

        history.importPending([PendingRoll(natural: 4, sides: 6, date: old)])

        XCTAssertEqual(history.history.map(\.result), [11, 4])
        XCTAssertEqual(history.history.last?.timestamp, old)
        XCTAssertEqual(history.history.last?.diceType, .d6)
    }

    func testMultipleDiceEnterHistory() {
        let history = DiceRollHistoryManager(defaults: makeDefaults())
        let viewModel = DiceRollerViewModel(history: history, shared: makeDefaults())
        viewModel.multipleDiceQuantity = 3
        viewModel.rollMultipleDice()
        XCTAssertEqual(history.history.count, 3)
    }
}
