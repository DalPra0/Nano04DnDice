import SwiftUI

struct TraitEditorView: View {
    @State var trait: CharacterTrait
    let onSave: (CharacterTrait) -> Void
    var onDelete: (() -> Void)?
    
    var body: some View {
        ItemEditorForm(
            title: "Feature or Trait",
            canSave: !trait.name.isEmpty,
            onSave: { onSave(trait) },
            onDelete: onDelete
        ) {
            Section("Trait") {
                TextField("Name", text: $trait.name)
                TextField("Source (Class, Race, Feat)", text: $trait.source)
            }
            
            Section("Description") {
                TextEditor(text: $trait.descriptionText)
                    .frame(minHeight: 120)
                    .accessibilityLabel("Description")
            }
        }
    }
}
