import SwiftUI
import SwiftData

struct CharacterSpellsTabView: View {
    @Bindable var character: PlayerCharacter
    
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
                                                    .fill(index < slot.used ? Color.accentColor : Color.gray.opacity(0.3))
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
                        Button(action: {
                            if character.spells == nil { character.spells = [] }
                            let newSpell = CharacterSpell(name: "New Spell", level: 1)
                            character.spells?.append(newSpell)
                        }) {
                            Image(systemName: "plus.circle.fill")
                        }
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
                                        VStack(alignment: .leading) {
                                            Text(spell.name).font(.body)
                                            Text("\(spell.castingTime) • \(spell.range)")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: spell.isPrepared ? "star.fill" : "star")
                                            .foregroundColor(.accentColor)
                                            .onTapGesture {
                                                if let index = character.spells?.firstIndex(where: { $0.id == spell.id }) {
                                                    character.spells?[index].isPrepared.toggle()
                                                }
                                            }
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
