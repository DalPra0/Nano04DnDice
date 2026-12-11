import SwiftUI

struct AttackEditorView: View {
    @State var attack: CharacterAttack
    let onSave: (CharacterAttack) -> Void
    var onDelete: (() -> Void)?
    
    var body: some View {
        ItemEditorForm(
            title: "Attack",
            canSave: !attack.name.isEmpty,
            onSave: { onSave(attack) },
            onDelete: onDelete
        ) {
            Section("Attack") {
                TextField("Name", text: $attack.name)
                Stepper("Attack Bonus: \(attack.attackBonus.formatted(.number.sign(strategy: .always())))",
                        value: $attack.attackBonus, in: -10...30)
            }
            
            Section {
                TextField("Damage Dice", text: $attack.damageDice)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Stepper("Damage Bonus: \(attack.damageBonus.formatted(.number.sign(strategy: .always())))",
                        value: $attack.damageBonus, in: -10...30)
                TextField("Damage Type", text: $attack.damageType)
            } header: {
                Text("Damage")
            } footer: {
                if DiceNotation(attack.damageDice) == nil {
                    Text("To roll damage, write the dice like 2d6 (up to 20d100).")
                }
            }
        }
    }
}
