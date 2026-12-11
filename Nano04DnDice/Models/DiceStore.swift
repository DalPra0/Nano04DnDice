import Foundation
import SwiftData

enum SchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }
    static var models: [any PersistentModel.Type] {
        [Campaign.self, NPC.self, InventoryItem.self, PlayerCharacter.self]
    }
}

enum DiceMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [SchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}

enum DiceStore {
    /// If the store can't be read, its file is left untouched and the app runs on a temporary in-memory one.
    static func make(url: URL? = nil) -> (container: ModelContainer, loadFailed: Bool) {
        let schema = Schema(versionedSchema: SchemaV1.self)
        let config = if let url {
            ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        } else {
            ModelConfiguration("DnDice", schema: schema,
                               groupContainer: .identifier("group.com.DalPra.DiceAndDragons"),
                               cloudKitDatabase: .none)
        }
        do {
            let container = try ModelContainer(for: schema, migrationPlan: DiceMigrationPlan.self, configurations: [config])
            return (container, false)
        } catch {
            print("SwiftData store could not be opened: \(error)")
            let memory = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
            // Only fails if the model definitions themselves are broken
            return (try! ModelContainer(for: schema, configurations: [memory]), true)
        }
    }
}
