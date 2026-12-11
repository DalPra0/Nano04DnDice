import Foundation
import AppIntents
import WidgetKit

/// A roll made outside the app (Siri, widget), waiting to enter the history
nonisolated struct PendingRoll: Codable {
    let natural: Int
    let sides: Int
    let date: Date
}

/// Everything the app, the widget and Siri share through the App Group
nonisolated enum AppGroup {
    static let id = "group.com.DalPra.DiceAndDragons"
    static var defaults: UserDefaults? { UserDefaults(suiteName: id) }
    
    enum Key {
        static let result = "lastDiceResult"
        static let natural = "lastDiceNatural"
        static let type = "lastDiceType"
        static let date = "lastRollDate"
        static let pending = "pendingRolls"
    }
    
    static func recordRoll(total: Int, natural: Int, sides: Int, defaults: UserDefaults? = AppGroup.defaults) {
        defaults?.set(total, forKey: Key.result)
        defaults?.set(natural, forKey: Key.natural)
        defaults?.set("D\(sides)", forKey: Key.type)
        defaults?.set(Date(), forKey: Key.date)
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    static func addPending(_ roll: PendingRoll, defaults: UserDefaults? = AppGroup.defaults) {
        let rolls = Array((pending(in: defaults) + [roll]).suffix(50))
        defaults?.set(try? JSONEncoder().encode(rolls), forKey: Key.pending)
    }
    
    static func takePending(defaults: UserDefaults? = AppGroup.defaults) -> [PendingRoll] {
        let rolls = pending(in: defaults)
        defaults?.removeObject(forKey: Key.pending)
        return rolls
    }
    
    private static func pending(in defaults: UserDefaults?) -> [PendingRoll] {
        guard let data = defaults?.data(forKey: Key.pending) else { return [] }
        return (try? JSONDecoder().decode([PendingRoll].self, from: data)) ?? []
    }
}

struct RollDiceIntent: AppIntent {
    static var title: LocalizedStringResource = "Roll Dice"
    static var description = IntentDescription("Roll a random dice")
    static var openAppWhenRun: Bool = false
    
    static var parameterSummary: some ParameterSummary {
        Summary("Roll a \(\.$diceType)")
    }
    
    @Parameter(title: "Dice Type", default: .d20)
    var diceType: DiceTypeEntity
    
    init() {
        self.diceType = .d20
    }
    
    init(diceType: DiceTypeEntity) {
        self.diceType = diceType
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let result = Int.random(in: 1...diceType.sides)
        
        AppGroup.recordRoll(total: result, natural: result, sides: diceType.sides)
        AppGroup.addPending(PendingRoll(natural: result, sides: diceType.sides, date: Date()))
        
        return .result(dialog: "You rolled a \(diceType.displayName) and got \(result)")
    }
}

enum DiceTypeEntity: String, AppEnum {
    case d4 = "D4"
    case d6 = "D6"
    case d8 = "D8"
    case d10 = "D10"
    case d12 = "D12"
    case d20 = "D20"
    case d100 = "D100"
    
    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        "Dice Type"
    }
    
    static var caseDisplayRepresentations: [DiceTypeEntity: DisplayRepresentation] {
        [
            .d4: "D4 (4 sides)",
            .d6: "D6 (6 sides)",
            .d8: "D8 (8 sides)",
            .d10: "D10 (10 sides)",
            .d12: "D12 (12 sides)",
            .d20: "D20 (20 sides)",
            .d100: "D100 (100 sides)"
        ]
    }
    
    var sides: Int {
        switch self {
        case .d4: return 4
        case .d6: return 6
        case .d8: return 8
        case .d10: return 10
        case .d12: return 12
        case .d20: return 20
        case .d100: return 100
        }
    }
    
    var displayName: String {
        self.rawValue
    }
}

struct QuickRollD20Intent: AppIntent {
    static var title: LocalizedStringResource = "Quick Roll D20"
    static var description = IntentDescription("Quickly roll a D20")
    static var openAppWhenRun: Bool = false
    
    static var parameterSummary: some ParameterSummary {
        Summary("Roll a D20")
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let result = Int.random(in: 1...20)
        
        AppGroup.recordRoll(total: result, natural: result, sides: 20)
        AppGroup.addPending(PendingRoll(natural: result, sides: 20, date: Date()))
        
        return .result(dialog: "You rolled a D20 and got \(result)")
    }
}
