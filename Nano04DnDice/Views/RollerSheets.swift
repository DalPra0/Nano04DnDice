import SwiftUI

/// Every screen the roller can present. One flag in `NavigationState` per screen.
private struct RollerSheets: ViewModifier {
    @ObservedObject var viewModel: DiceRollerViewModel
    @ObservedObject var themeManager: ThemeManager

    private var theme: DiceCustomization { themeManager.currentTheme }

    func body(content: Content) -> some View {
        content
        .sheet(isPresented: $viewModel.navigation.showHistory) {
            DiceRollHistoryView().cappedText()
        }
        .sheet(isPresented: $viewModel.navigation.showDetailedStats) {
            DetailedStatisticsView(themeManager: themeManager).cappedText()
        }
        .sheet(isPresented: $viewModel.navigation.showAudioSettings) {
            AudioSettingsView(themeManager: themeManager).cappedText()
        }
        .sheet(isPresented: $viewModel.navigation.showCampaignManager) {
            CampaignManagerView().cappedText()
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
            .cappedText()
        }
        .sheet(isPresented: $viewModel.navigation.showThemesList) {
            ThemesListView().cappedText()
        }
        .sheet(isPresented: $viewModel.navigation.showCustomizer) {
            ThemeCustomizerView().cappedText()
        }
        .sheet(isPresented: $viewModel.navigation.showCustomDice) {
            CustomDiceSheet(
                diceSides: $viewModel.customDiceSides,
                proficiencyBonus: $viewModel.proficiencyBonus,
                onConfirm: viewModel.confirmCustomDice
            )
            .cappedText()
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
            .cappedText()
        }
        .fullScreenCover(isPresented: $viewModel.navigation.showARDice) {
            ARDiceView(themeManager: themeManager)
            .cappedText()
        }
    }
}

private extension View {
    /// Past this size the custom headers and tab bars leave no room for content.
    /// Sheets don't inherit a cap set on the presenter, so each one gets it.
    func cappedText() -> some View {
        dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

extension View {
    func rollerSheets(viewModel: DiceRollerViewModel, themeManager: ThemeManager) -> some View {
        modifier(RollerSheets(viewModel: viewModel, themeManager: themeManager))
    }
}
