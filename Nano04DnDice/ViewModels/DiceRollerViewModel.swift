
import SwiftUI
import Combine

private enum ViewModelConstants {
    static let appGroup = "group.com.DalPra.DiceAndDragons"
    
    enum UserDefaultsKeys {
        static let lastDiceResult = "lastDiceResult"
        static let lastDiceType = "lastDiceType"
        static let lastRollDate = "lastRollDate"
    }
}

@MainActor
class DiceRollerViewModel: ObservableObject {
    // MARK: - Dice State
    /// Current rolling animation state
    @Published var rolling = false
    /// Primary dice roll result (or selected result in advantage/disadvantage)
    @Published var result: Int?
    /// Secondary result for advantage/disadvantage rolls
    @Published var secondResult: Int?
    /// Display value for WebView animation
    @Published var currentRoll = 1
    /// Ambient glow animation intensity
    @Published var glowIntensity: Double = 0.3
    /// Currently selected dice type (d4-d100 or custom)
    @Published var selectedDiceType: DiceType = .d20
    /// Roll modifier: normal, blessed (advantage), or cursed (disadvantage)
    @Published var rollMode: RollMode = .normal
    
    // MARK: - Dice Configuration
    @Published var customDiceSides: String = "20"
    @Published var proficiencyBonus: Int = 0
    
    // MARK: - Multiple Dice
    @Published var multipleDiceQuantity: Int = 2
    @Published var multipleDiceType: DiceType = .d6
    @Published var multipleDiceResult: MultipleDiceRoll?
    
    // MARK: - Navigation (Extracted to separate state)
    @Published var navigation = NavigationState()
    
    // MARK: - Dependencies
    private let audioManager = AudioManager.shared
    private let historyManager: DiceRollHistoryManager
    private var bonusBeforeAttack: Int?
    private let subscriptionManager = SubscriptionManager.shared
    
    /// The 3D scene reports the end of a roll; past this we finish without it (animation is 1.5s)
    var rollTimeout: Duration = .seconds(3)
    private var rollFallback: Task<Void, Never>?
    
    init(history: DiceRollHistoryManager = .shared) {
        historyManager = history
    }
    
    var hasResult: Bool {
        result != nil
    }
    
    var isCritical: Bool {
        guard let result = result else { return false }
        return result - proficiencyBonus == selectedDiceType.sides
    }
    
    var isFumble: Bool {
        guard let result = result else { return false }
        return result - proficiencyBonus == 1
    }
    
    var isSuccess: Bool {
        guard let result = result else { return false }
        return result >= (selectedDiceType.sides / 2)
    }
    
    
    func startAmbientAnimation() {
        withAnimation(Animation.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            glowIntensity = 0.6
        }
    }
    
    func selectDiceType(_ type: DiceType) {
        restoreBonus()
        selectedDiceType = type
        result = nil
        secondResult = nil
    }
    
    func selectRollMode(_ mode: RollMode) {
        rollMode = mode
        result = nil
        secondResult = nil
    }
    
    func confirmCustomDice() {
        if let sides = Int(customDiceSides), sides >= 2, sides <= 100 {
            restoreBonus()
            selectedDiceType = .custom(sides: sides)
            navigation.showCustomDice = false
        }
    }
    
    static func resolve(_ first: Int, _ second: Int, mode: RollMode) -> (kept: Int, discarded: Int) {
        let keepsHigher = mode != .cursed
        return (first >= second) == keepsHigher ? (first, second) : (second, first)
    }
    
    /// Trigger a dice roll with animation and audio
    /// Handles advantage/disadvantage rolls by generating 2 results
    /// Thread-safe: @MainActor ensures UI updates on main thread
    func rollDice() {
        guard !rolling else {
            print("[Dice] Already rolling, ignoring tap")
            return
        }
        restoreBonus()
        startRoll()
    }
    
    /// Rolls a d20 with an attack's bonus; the player's own bonus comes back afterwards.
    func rollAttack(bonus: Int) {
        guard !rolling else { return }
        selectDiceType(.d20)
        bonusBeforeAttack = proficiencyBonus
        proficiencyBonus = bonus
        startRoll()
    }
    
    private func restoreBonus() {
        guard let own = bonusBeforeAttack else { return }
        proficiencyBonus = own
        bonusBeforeAttack = nil
    }
    
    private func startRoll() {
        // Lock state immediately to prevent race conditions
        rolling = true
        result = nil
        secondResult = nil
        
        let haptic = UIImpactFeedbackGenerator(style: .medium)
        haptic.impactOccurred()
        
        // Generate roll values
        let sides = selectedDiceType.sides
        var finalRoll = Int.random(in: 1...sides)
        var discarded: Int? = nil
        
        // Handle advantage/disadvantage
        if rollMode != .normal {
            let pair = Self.resolve(finalRoll, Int.random(in: 1...sides), mode: rollMode)
            finalRoll = pair.kept
            discarded = pair.discarded
        }
        
        // Store values for WebView animation
        currentRoll = finalRoll
        secondResult = discarded
        
        // Play sound
        audioManager.playDiceRoll()
        
        // Animate glow - Pro users get epic glow on high rolls
        let maxGlowValue = (subscriptionManager.isPro && finalRoll == selectedDiceType.sides) ? 1.5 : 1.0
        withAnimation(.easeInOut(duration: 0.3)) {
            glowIntensity = maxGlowValue
        }
        
        rollFallback?.cancel()
        rollFallback = Task { [weak self, rollTimeout] in
            try? await Task.sleep(for: rollTimeout)
            guard !Task.isCancelled else { return }
            self?.finishRoll()
        }
    }
    
    /// Ends the roll in progress, once. Safe to call from the scene and from the fallback.
    func finishRoll() {
        guard rolling else { return }
        rollFallback?.cancel()
        handleRollComplete(currentRoll)
    }
    
    func handleRollComplete(_ finalResult: Int) {
        // Validate result is within dice range
        guard finalResult >= 1 && finalResult <= selectedDiceType.sides else {
            print("⚠️ Invalid roll result \(finalResult) for d\(selectedDiceType.sides)")
            rolling = false
            return
        }
        
        // Calculate final result with proficiency bonus
        let totalResult = finalResult + proficiencyBonus
        result = totalResult
        rolling = false
        
        // Save to history
        let entry = DiceRollEntry(
            diceType: selectedDiceType,
            result: totalResult,
            secondResult: secondResult,
            rollMode: rollMode,
            proficiencyBonus: proficiencyBonus
        )
        historyManager.addRoll(entry)
        
        if let sharedDefaults = UserDefaults(suiteName: ViewModelConstants.appGroup) {
            sharedDefaults.set(finalResult + proficiencyBonus, forKey: ViewModelConstants.UserDefaultsKeys.lastDiceResult)
            sharedDefaults.set(selectedDiceType.name, forKey: ViewModelConstants.UserDefaultsKeys.lastDiceType)
            sharedDefaults.set(Date(), forKey: ViewModelConstants.UserDefaultsKeys.lastRollDate)
        }
        
        withAnimation(.easeInOut(duration: 0.5)) {
            glowIntensity = 0.3
        }
        
        if finalResult == selectedDiceType.sides {
            audioManager.playCritical()
            let haptic = UINotificationFeedbackGenerator()
            haptic.notificationOccurred(.success)
        } else if finalResult == 1 {
            audioManager.playFumble()
            let haptic = UINotificationFeedbackGenerator()
            haptic.notificationOccurred(.error)
        } else {
            let haptic = UIImpactFeedbackGenerator(style: .light)
            haptic.impactOccurred()
        }
    }
    
    func continueAfterResult() {
        restoreBonus()
        result = nil
        secondResult = nil
        multipleDiceResult = nil
        currentRoll = Int.random(in: 1...selectedDiceType.sides)
    }
    
    func rollMultipleDice() {
        guard !rolling else {
            print("[Dice] Already rolling, ignoring tap")
            return
        }
        
        rolling = true
        multipleDiceResult = nil
        
        let haptic = UIImpactFeedbackGenerator(style: .heavy)
        haptic.impactOccurred()
        
        var results: [Int] = []
        for _ in 0..<multipleDiceQuantity {
            results.append(Int.random(in: 1...multipleDiceType.sides))
        }
        
        let roll = MultipleDiceRoll(
            diceType: multipleDiceType,
            quantity: multipleDiceQuantity,
            results: results
        )
        
        multipleDiceResult = roll
        rolling = false
        
        audioManager.playDiceRoll()
        
        let hasCritical = results.contains(multipleDiceType.sides)
        let hasFumble = results.contains(1)
        
        if hasCritical {
            audioManager.playCritical()
            let haptic = UINotificationFeedbackGenerator()
            haptic.notificationOccurred(.success)
        } else if hasFumble {
            audioManager.playFumble()
            let haptic = UINotificationFeedbackGenerator()
            haptic.notificationOccurred(.error)
        } else {
            let haptic = UIImpactFeedbackGenerator(style: .light)
            haptic.impactOccurred()
        }
    }
}
