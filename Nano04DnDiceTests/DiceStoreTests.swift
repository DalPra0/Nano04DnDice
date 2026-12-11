import XCTest
import SwiftData
@testable import Nano04DnDice

final class DiceStoreTests: XCTestCase {

    func testUnreadableStoreFallsBackToMemoryAndKeepsTheFile() throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID()).store")
        try Data("not a database".utf8).write(to: url)

        let (container, loadFailed) = DiceStore.make(url: url)

        XCTAssertTrue(loadFailed)
        XCTAssertTrue(container.configurations.allSatisfy(\.isStoredInMemoryOnly))
        XCTAssertEqual(try Data(contentsOf: url), Data("not a database".utf8))
    }

    func testStoreWrittenWithoutVersionedSchemaStillOpens() throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID()).store")
        do {
            let schema = Schema([Campaign.self, NPC.self, InventoryItem.self, PlayerCharacter.self])
            let config = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
            let context = ModelContext(try ModelContainer(for: schema, configurations: [config]))
            context.insert(PlayerCharacter(name: "Aria"))
            try context.save()
        }

        let (container, loadFailed) = DiceStore.make(url: url)

        XCTAssertFalse(loadFailed)
        let names = try ModelContext(container).fetch(FetchDescriptor<PlayerCharacter>()).map(\.name)
        XCTAssertEqual(names, ["Aria"])
    }
}
