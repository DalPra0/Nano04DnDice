
import SwiftUI

struct DiceSelectorView: View {
    let selectedDiceType: DiceType
    let accentColor: Color
    let onSelectDice: (DiceType) -> Void
    let onShowCustomDice: () -> Void
    let onShowMultipleDice: () -> Void
    
    var body: some View {
        VStack(spacing: DesignSystem.Spacing.xs) {  // 8pt
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: DesignSystem.Spacing.xs) {  // 8pt
                ForEach([DiceType.d4, .d6, .d8, .d10, .d12, .d20], id: \.self) { dice in
                    diceButton(dice)
                }
            }
            
            HStack(spacing: DesignSystem.Spacing.xs) {  // 8pt
                customDiceButton
                multipleDiceButton
            }
        }
        .enableInjection()
    }

    #if DEBUG
    @ObserveInjection var forceRedraw
    #endif
    
    
    private func diceButton(_ dice: DiceType) -> some View {
        Button(action: { onSelectDice(dice) }) {
            Text(dice.shortName)
                .font(.custom("PlayfairDisplay-Bold", size: 18))
                .foregroundStyle(selectedDiceType == dice ? .black : accentColor)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(selectedDiceType == dice ? accentColor : DesignSystem.Colors.backgroundSecondary)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(accentColor.opacity(0.5), lineWidth: 1.5)
                        )
                )
        }
        .accessibilityLabel("\(dice.sides)-sided die")
        .accessibilityHint(selectedDiceType == dice ? "Selected" : "Selects this die")
        .accessibilityAddTraits(selectedDiceType == dice ? [.isButton, .isSelected] : .isButton)
    }
    
    private var customDiceButton: some View {
        Button(action: onShowCustomDice) {
            HStack(spacing: DesignSystem.Spacing.xxs + 2) {  // 6pt
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 14))
                Text(selectedDiceType.isCustom ? "D\(selectedDiceType.sides)" : "D?")
                    .font(.custom("PlayfairDisplay-Bold", size: 18))
            }
            .foregroundStyle(selectedDiceType.isCustom ? .black : accentColor)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusSmall + 2)
                    .fill(selectedDiceType.isCustom ? accentColor : DesignSystem.Colors.backgroundSecondary)
                    .overlay(
                        RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusSmall + 2)
                            .stroke(accentColor.opacity(0.5), lineWidth: 1.5)
                    )
            )
        }
        .accessibilityLabel(selectedDiceType.isCustom ? "Custom \(selectedDiceType.sides)-sided die" : "Custom die")
        .accessibilityHint(selectedDiceType.isCustom ? "Selected. Edits the custom die" : "Sets up a custom die")
        .accessibilityAddTraits(selectedDiceType.isCustom ? [.isButton, .isSelected] : .isButton)
    }
    
    private var multipleDiceButton: some View {
        Button(action: onShowMultipleDice) {
            HStack(spacing: DesignSystem.Spacing.xxs + 2) {  // 6pt
                Image(systemName: "square.on.square")
                    .font(.system(size: 14))
                Text("×D")
                    .font(.custom("PlayfairDisplay-Bold", size: 18))
            }
            .foregroundStyle(accentColor)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusSmall + 2)
                    .fill(DesignSystem.Colors.backgroundSecondary)
                    .overlay(
                        RoundedRectangle(cornerRadius: DesignSystem.Spacing.radiusSmall + 2)
                            .stroke(accentColor.opacity(0.5), lineWidth: 1.5)
                    )
            )
        }
        .accessibilityLabel("Multiple dice")
        .accessibilityHint("Rolls several dice at once")
    }
}
