
import SwiftUI

struct DiceDisplayView: View {
    let diceSize: CGFloat
    let currentNumber: Int
    let isRolling: Bool
    let glowIntensity: Double
    let diceBorderColor: Color
    let accentColor: Color
    let diceSides: Int
    let theme: DiceCustomization // Adicionado
    let onRollComplete: (Int) -> Void
    
    @State private var isSceneLoaded = false
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusXLarge)
                .stroke(
                    LinearGradient(
                        colors: [
                            diceBorderColor.opacity(0.8),
                            diceBorderColor.opacity(0.3),
                            diceBorderColor.opacity(0.8)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 3
                )
                .frame(width: diceSize, height: diceSize)
                .shadow(color: diceBorderColor.opacity(0.5), radius: 16)
            
            RoundedRectangle(cornerRadius: 18)
                .fill(
                    RadialGradient(
                        colors: [
                            Color.black.opacity(0.4),
                            Color.black.opacity(0.8)
                        ],
                        center: .center,
                        startRadius: 30,
                        endRadius: 100
                    )
                )
                .frame(width: diceSize - 6, height: diceSize - 6)
            
            ThreeJSWebView(
                currentNumber: currentNumber,
                isRolling: isRolling,
                diceSides: diceSides,
                theme: theme, // Passando o tema
                onRollComplete: onRollComplete,
                onSceneLoaded: { isSceneLoaded = true }
            )
            .frame(width: diceSize - 8, height: diceSize - 8)
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusLarge))
            .shadow(color: accentColor.opacity(glowIntensity), radius: 18)
            
            if !isSceneLoaded {
                ProgressView().tint(accentColor)
            }
        }
        .enableInjection()
    }

    #if DEBUG
    @ObserveInjection var forceRedraw
    #endif
}
