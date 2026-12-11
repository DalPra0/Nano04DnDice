import SwiftUI

/// Every screen the roller can present. One flag in `NavigationState` per screen.
private struct RollerSheets: ViewModifier {
    @ObservedObject var viewModel: DiceRollerViewModel
    @ObservedObject var themeManager: ThemeManager

    private var theme: DiceCustomization { themeManager.currentTheme }

    func body(content: Content) -> some View {
        content
        .sheet(isPresented: $viewModel.navigation.showHistory) {
            DiceRollHistoryView()
        }
        .sheet(isPresented: $viewModel.navigation.showDetailedStats) {
            DetailedStatisticsView(themeManager: themeManager)
        }
        .sheet(isPresented: $viewModel.navigation.showAudioSettings) {
            AudioSettingsView(themeManager: themeManager)
        }
        .sheet(isPresented: $viewModel.navigation.showCampaignManager) {
            CampaignManagerView()
        }
        .sheet(isPresented: $viewModel.navigation.showCharacterSheet) {
            CharacterSheetView(onRollAttack: { bonus in
                // Let the sheet close before the die moves
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    viewModel.rollAttack(bonus: bonus)
                }
            }, onRollDamage: { notation, bonus in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    viewModel.rollDamage(notation, bonus: bonus)
                }
            })
        }
        .sheet(isPresented: $viewModel.navigation.showThemesList) {
            ThemesListView()
        }
        .sheet(isPresented: $viewModel.navigation.showCustomizer) {
            ThemeCustomizerView()
        }
        .sheet(isPresented: $viewModel.navigation.showCustomDice) {
            CustomDiceSheet(
                diceSides: $viewModel.customDiceSides,
                proficiencyBonus: $viewModel.proficiencyBonus,
                onConfirm: viewModel.confirmCustomDice
            )
        }
        .sheet(isPresented: $viewModel.navigation.showMultipleDice, onDismiss: {
            viewModel.multipleDiceResult = nil
        }) {
            MultipleDiceSheet(
                quantity: $viewModel.multipleDiceQuantity,
                diceType: $viewModel.multipleDiceType,
                result: $viewModel.multipleDiceResult,
                onConfirm: viewModel.rollMultipleDice,
                backgroundColor: theme.backgroundColor.color,
                accentColor: theme.accentColor.color,
                borderColor: theme.diceBorderColor.color
            )
        }
        .fullScreenCover(isPresented: $viewModel.navigation.showARDice) {
            ARDiceView(themeManager: themeManager)
        }
    }
}

extension View {
    func rollerSheets(viewModel: DiceRollerViewModel, themeManager: ThemeManager) -> some View {
        modifier(RollerSheets(viewModel: viewModel, themeManager: themeManager))
    }
}
