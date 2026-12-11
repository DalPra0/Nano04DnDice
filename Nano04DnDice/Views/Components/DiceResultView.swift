
import SwiftUI

struct DiceResultView: View {
    let result: Int
    let secondResult: Int?
    let rollMode: RollMode
    let diceSides: Int
    let accentColor: Color
    let backgroundColor: Color
    let shadowEnabled: Bool
    let glowIntensity: Double
    let proficiencyBonus: Int
    let onContinue: () -> Void
    
    private var baseRoll: Int {
        result - proficiencyBonus
    }
    
    private var isCritical: Bool {
        baseRoll == diceSides
    }
    
    private var isFumble: Bool {
        baseRoll == 1
    }
    
    var body: some View {
        VStack(spacing: 12) {
            if rollMode != .normal, let second = secondResult {
                VStack(spacing: 4) {
                    Text(rollMode == .blessed ? "BLESSED" : "CURSED")
                        .font(.custom("PlayfairDisplay-Bold", size: 18))
                        .foregroundColor(rollMode == .blessed ? .green : .red)
                        .tracking(2)
                    
                    HStack(spacing: 8) {
                        VStack(spacing: 0) {
                            Text("[\(second)]")
                                .font(.custom("PlayfairDisplay-Regular", size: 22))
                                .strikethrough()
                            Text("Discarded")
                                .font(.caption2)
                        }
                        .foregroundColor(backgroundColor.contrastTextTertiary)
                        
                        Text("[\(baseRoll)]")
                            .font(.custom("PlayfairDisplay-Bold", size: 24))
                            .foregroundColor(accentColor)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Kept \(baseRoll), discarded \(second)")
                }
            }
            
            if proficiencyBonus != 0 {
                HStack(spacing: 4) {
                    Text("\(baseRoll)")
                        .font(.custom("PlayfairDisplay-Black", size: 38))
                        .foregroundColor(accentColor)
                    
                    Text("\(proficiencyBonus >= 0 ? "+" : "")\(proficiencyBonus)")
                        .font(.custom("PlayfairDisplay-Bold", size: 28))
                        .foregroundColor(backgroundColor.contrastTextSecondary)
                    
                    Text("=")
                        .font(.custom("PlayfairDisplay-Regular", size: 28))
                        .foregroundColor(backgroundColor.contrastTextTertiary)
                    
                    Text("\(result)")
                        .font(.custom("PlayfairDisplay-Black", size: 48))
                        .foregroundColor(accentColor)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Resultado: \(baseRoll) mais \(proficiencyBonus) igual a \(result)")
            } else {
                Text("\(result)")
                    .font(.custom("PlayfairDisplay-Black", size: 56))
                    .foregroundColor(accentColor)
                    .accessibilityLabel("Resultado: \(result)")
            }
            
            if let text = resultText {
                Text(text)
                    .font(.custom("PlayfairDisplay-Black", size: 24))
                    .foregroundColor(resultColor)
                    .tracking(2)
                    .accessibilityLabel(text == "CRITICAL!" ? "Crítico!" : text == "FUMBLE!" ? "Falha crítica!" : text)
            }
            
            ActionButton(
                title: "CONTINUE",
                accentColor: accentColor,
                shadowEnabled: shadowEnabled,
                glowIntensity: glowIntensity,
                action: onContinue
            )
            .accessibilityLabel("Continuar")
            .accessibilityHint("Toque para rolar novamente")
        }
        .enableInjection()
    }

    #if DEBUG
    @ObserveInjection var forceRedraw
    #endif
    
    
    private var resultText: String? {
        if isCritical {
            return "CRITICAL!"
        } else if isFumble {
            return "FUMBLE!"
        } else {
            return nil
        }
    }
    
    private var resultColor: Color {
        if isCritical {
            return .green
        } else if isFumble {
            return .red
        } else {
            return accentColor
        }
    }
}
