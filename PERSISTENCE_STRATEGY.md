# Data persistence

| Data | Where | Notes |
|---|---|---|
| Campaigns, NPCs, inventory, character sheets | SwiftData, in the App Group container (store name `DnDice`) | `DiceStore.make()`, `cloudKitDatabase: .none` |
| Themes (`savedThemes`, `currentTheme`) | `UserDefaults.standard`, JSON of `DiceCustomization` | Written by version 1.0: keep keys and format |
| Roll history (`diceRollHistory`, last 50) | `UserDefaults.standard`, JSON | |
| Sound settings (`isSFXEnabled`, `masterVolume`) | `UserDefaults.standard` | |
| Last roll and rolls made by Siri or the widget | App Group `group.com.DalPra.DiceAndDragons` | `AppGroup` in `RollDiceIntent.swift`; pending rolls enter the history when the app opens |

Nothing leaves the device: there is no account, server or iCloud sync.

## Rules

- **Schema changes:** `SchemaV1.models` points at the live `@Model` classes, so editing one changes V1 too, and a V2 listing the same classes would have the same checksum and fail to open. Before the first model change, freeze V1: copy the four models as nested types inside `SchemaV1`, keep them as released, then add `SchemaV2` with the new classes and a stage in `DiceMigrationPlan` (both in `Models/DiceStore.swift`).
- **Unreadable store:** the file is left untouched, the app runs on a temporary in-memory store and warns the user.
- **Themes, history and sound stay in `UserDefaults`:** 1.0 users only have themes there, which already load; moving them to SwiftData would add risk and no benefit.
- **Persisted enum cases** (`SoundType`, `RollMode`, `DiceTexture`, `BackgroundType`) and unused theme fields stay in the models, so old JSON still decodes.
