import SwiftUI
import SwiftData

struct CharacterCombatTabView: View {
    @Bindable var character: PlayerCharacter
    let onRollAttack: (Int) -> Void
    let onRollDamage: (DiceNotation, Int) -> Void
    @State private var editingAttack: CharacterAttack?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // HP & Resting Section
                VStack(spacing: 16) {
                    HStack {
                        Text("Hit Points")
                            .font(.headline)
                        Spacer()
                        Text("\(character.hitPoints) / \(character.maxHitPoints)")
                            .font(.headline)
                    }
                    
                    ProgressView(value: character.healthPercentage)
                        .tint(healthColor)
                    
                    HStack(spacing: 16) {
                        Button(action: {
                            // Short Rest
                            character.shortRest(healing: Int.random(in: 1...8) + character.conModifier) // Simplified hit die
                        }) {
                            Text("Short Rest")
                                .font(.subheadline).bold()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(Color.orange.opacity(0.2))
                                .foregroundColor(.orange)
                                .cornerRadius(8)
                        }
                        
                        Button(action: {
                            // Long Rest
                            character.longRest()
                        }) {
                            Text("Long Rest")
                                .font(.subheadline).bold()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(Color.blue.opacity(0.2))
                                .foregroundColor(.blue)
                                .cornerRadius(8)
                        }
                    }
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                
                // Attacks
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Attacks & Spellcasting")
                            .font(.headline)
                        Spacer()
                        Button(action: {
                            editingAttack = CharacterAttack(name: "New Attack", attackBonus: character.proficiencyBonus + character.strModifier, damageDice: "1d8", damageBonus: character.strModifier, damageType: "Slashing")
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .frame(minWidth: 44, minHeight: 44)
                        }
                        .accessibilityLabel("Add attack")
                    }
                    
                    if (character.attacks ?? []).isEmpty {
                        Text("No attacks configured.")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        ForEach(character.attacks ?? []) { attack in
                            HStack(spacing: 8) {
                                Button {
                                    editingAttack = attack
                                } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(attack.name)
                                            .font(.headline)
                                        Text(attack.damageType)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityHint("Edits this attack")
                                
                                damageButton(attack)
                                
                                Button(action: {
                                    onRollAttack(attack.attackBonus)
                                    dismiss()
                                }) {
                                    rollLabel("\(attack.attackBonus.formatted(.number.sign(strategy: .always()))) TO HIT")
                                }
                            }
                            .padding(.vertical, 4)
                            Divider()
                        }
                    }
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                
                // Equipment
                VStack(alignment: .leading, spacing: 12) {
                    Text("Armor & Defense")
                        .font(.headline)
                    
                    EquipmentRow(icon: "shield.fill", title: "Armor", name: character.equippedArmor)
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
            }
            .padding()
        }
        .sheet(item: $editingAttack) { attack in
            AttackEditorView(
                attack: attack,
                onSave: { character.upsert($0) },
                onDelete: (character.attacks ?? []).contains { $0.id == attack.id }
                    ? { character.removeAttack(id: attack.id) }
                    : nil
            )
        }
    }
    
    private func damageButton(_ attack: CharacterAttack) -> some View {
        let notation = DiceNotation(attack.damageDice)
        let bonus = attack.damageBonus == 0 ? "" : attack.damageBonus.formatted(.number.sign(strategy: .always()))
        return Button {
            guard let notation else { return }
            onRollDamage(notation, attack.damageBonus)
            dismiss()
        } label: {
            rollLabel(attack.damageDice + bonus)
        }
        .disabled(notation == nil)
        .opacity(notation == nil ? 0.4 : 1)
        .accessibilityLabel("Roll damage \(attack.damageDice + bonus)")
    }
    
    private func rollLabel(_ text: String) -> some View {
        Text(text)
            .font(.subheadline).bold()
            .lineLimit(1)
            .padding(.horizontal, 10)
            .frame(minHeight: 44)
            .background(Color.accentColor.opacity(0.2))
            .foregroundColor(.accentColor)
            .cornerRadius(8)
    }
    
    private var healthColor: Color {
        if character.healthPercentage > 0.6 { return .green }
        if character.healthPercentage > 0.3 { return .orange }
        return .red
    }
}

struct EquipmentRow: View {
    let icon: String
    let title: String
    let name: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.accentColor)
                .frame(width: 24)
            VStack(alignment: .leading) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(name.isEmpty ? "None" : name)
                    .font(.body)
            }
        }
    }
}
