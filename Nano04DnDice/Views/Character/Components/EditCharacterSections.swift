
import SwiftUI

struct EditCharacterSkillsSection: View {
    @Binding var selectedSkills: Set<Skill>
    
    var body: some View {
        Section("Proficient Skills") {
            ForEach(Skill.allCases, id: \.self) { skill in
                Toggle(isOn: Binding(
                    get: { selectedSkills.contains(skill) },
                    set: { isOn in
                        if isOn {
                            selectedSkills.insert(skill)
                        } else {
                            selectedSkills.remove(skill)
                        }
                    }
                )) {
                    HStack {
                        Text(skill.rawValue)
                        Text("(\(skill.abilityScore.rawValue))")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
    }
}

struct EditCharacterSavingThrowsSection: View {
    @Binding var selectedSavingThrows: Set<AbilityScore>
    
    var body: some View {
        Section("Proficient Saving Throws") {
            ForEach(AbilityScore.allCases, id: \.self) { ability in
                Toggle(ability.fullName, isOn: Binding(
                    get: { selectedSavingThrows.contains(ability) },
                    set: { isOn in
                        if isOn {
                            selectedSavingThrows.insert(ability)
                        } else {
                            selectedSavingThrows.remove(ability)
                        }
                    }
                ))
            }
        }
    }
}

