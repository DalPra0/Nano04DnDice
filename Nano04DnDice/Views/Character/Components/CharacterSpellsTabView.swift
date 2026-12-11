import SwiftUI
import SwiftData

struct CharacterSpellsTabView: View {
    @Bindable var character: PlayerCharacter
    @State private var editingSpell: CharacterSpell?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Spellcasting Info
                HStack {
                    VStack {
                        Text("Ability")
                            .font(.caption).foregroundColor(.secondary)
                        Text(character.spellcastingAbility ?? "INT")
                            .font(.headline)
                    }
                    Spacer()
                    VStack {
                        Text("Save DC")
                            .font(.caption).foregroundColor(.secondary)
                        Text("\(8 + character.proficiencyBonus + spellcastingModifier)")
                            .font(.headline)
                    }
                    Spacer()
                    VStack {
                        Text("Attack Bonus")
                            .font(.caption).foregroundColor(.secondary)
                        Text((character.proficiencyBonus + spellcastingModifier).formatted(.number.sign(strategy: .always())))
                            .font(.headline)
                    }
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                
                // Spell Slots Tracking
                VStack(alignment: .leading, spacing: 12) {
                    Text("Spell Slots")
                        .font(.headline)
                    
                    if (1...9).allSatisfy({ character.spellSlot(level: $0).total == 0 }) {
                        Text("Set your spell slots in Edit Character.")
                            .foregroundColor(.secondary)
                    }
                    
                    ForEach(1...9, id: \.self) { level in
                        let slot = character.spellSlot(level: level)
                        if slot.total > 0 {
                            HStack {
                                Text("Lvl \(level)")
                                    .frame(width: 50, alignment: .leading)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 0) {
                                        ForEach(0..<slot.total, id: \.self) { index in
                                            Button {
                                                character.toggleSpellSlot(level: level, index: index)
                                            } label: {
                                                Circle()
                                                    .fill(index < slot.used ? AnyShapeStyle(.tint) : AnyShapeStyle(Color.gray.opacity(0.3)))
                                                    .frame(width: 20, height: 20)
                                                    .frame(width: 32, height: 44)
                                            }
                                            .accessibilityLabel("Level \(level) slot \(index + 1), \(index < slot.used ? "used" : "available")")
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                
                // Spells List
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Spells")
                            .font(.headline)
                        Spacer()
                        Button(action: { editingSpell = CharacterSpell(name: "New Spell", level: 1) }) {
                            Image(systemName: "plus.circle.fill")
                                .frame(minWidth: 44, minHeight: 44)
                        }
                        .accessibilityLabel("Add spell")
                    }
                    
                    if (character.spells ?? []).isEmpty {
                        Text("No spells added.")
                            .foregroundColor(.secondary)
                            .padding()
                    } else {
                        ForEach(0...9, id: \.self) { level in
                            let levelSpells = (character.spells ?? []).filter { $0.level == level }
                            if !levelSpells.isEmpty {
                                Text(level == 0 ? "Cantrips" : "Level \(level)")
                                    .font(.subheadline)
                                    .bold()
                                    .padding(.top, 4)
                                
                                ForEach(levelSpells) { spell in
                                    HStack {
                                        Button {
                                            editingSpell = spell
                                        } label: {
                                            VStack(alignment: .leading) {
                                                Text(spell.name).font(.body)
                                                Text("\(spell.castingTime) • \(spell.range)")
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityHint("Edits this spell")
                                        
                                        Button {
                                            var toggled = spell
                                            toggled.isPrepared.toggle()
                                            character.upsert(toggled)
                                        } label: {
                                            Image(systemName: spell.isPrepared ? "star.fill" : "star")
                                                .foregroundColor(.accentColor)
                                                .frame(width: 44, height: 44)
                                        }
                                        .accessibilityLabel(spell.isPrepared ? "Prepared" : "Not prepared")
                                    }
                                    .padding(.vertical, 4)
                                    Divider()
                                }
                            }
                        }
                    }
                }
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
            }
            .padding()
        }
        .sheet(item: $editingSpell) { spell in
            SpellEditorView(
                spell: spell,
                onSave: { character.upsert($0) },
                onDelete: (character.spells ?? []).contains { $0.id == spell.id }
                    ? { character.removeSpell(id: spell.id) }
                    : nil
            )
        }
    }
    
    private var spellcastingModifier: Int {
        switch character.spellcastingAbility ?? "INT" {
        case "INT": return character.intModifier
        case "WIS": return character.wisModifier
        case "CHA": return character.chaModifier
        default: return 0
        }
    }
}
