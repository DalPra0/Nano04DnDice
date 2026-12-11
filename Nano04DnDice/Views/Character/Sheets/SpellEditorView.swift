import SwiftUI

struct SpellEditorView: View {
    @State var spell: CharacterSpell
    let onSave: (CharacterSpell) -> Void
    var onDelete: (() -> Void)?
    
    var body: some View {
        ItemEditorForm(
            title: "Spell",
            canSave: !spell.name.isEmpty,
            onSave: { onSave(spell) },
            onDelete: onDelete
        ) {
            Section("Spell") {
                TextField("Name", text: $spell.name)
                Picker("Level", selection: $spell.level) {
                    Text("Cantrip").tag(0)
                    ForEach(1...9, id: \.self) { Text("Level \($0)").tag($0) }
                }
                Toggle("Prepared", isOn: $spell.isPrepared)
            }
            
            Section("Casting") {
                LabeledContent("Time") { TextField("1 Action", text: $spell.castingTime) }
                LabeledContent("Range") { TextField("60 ft", text: $spell.range) }
                LabeledContent("Components") { TextField("V, S", text: $spell.components) }
                LabeledContent("Duration") { TextField("Instantaneous", text: $spell.duration) }
            }
            
            Section("Description") {
                TextEditor(text: $spell.descriptionText)
                    .frame(minHeight: 100)
                    .accessibilityLabel("Description")
            }
        }
    }
}
