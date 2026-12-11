
import SwiftUI
import SwiftData

struct CharacterSelectorSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    @Query(sort: \PlayerCharacter.name) private var characters: [PlayerCharacter]
    @State private var showingAddCharacter = false
    @State private var characterToDelete: PlayerCharacter?
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(characters) { character in
                    Button(action: {
                        setActiveCharacter(character)
                        dismiss()
                    }) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(character.name)
                                    .font(.headline)
                                Text("\(character.race) \(character.characterClass) • Lvl \(character.level)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            if character.isActive {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                            }
                        }
                    }
                }
                .onDelete { characterToDelete = $0.first.map { characters[$0] } }
            }
            .confirmDeletion(of: $characterToDelete, title: "Delete character?") { modelContext.delete($0) }
            .navigationTitle("Select Character")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddCharacter = true }) {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add character")
                }
            }
            .sheet(isPresented: $showingAddCharacter) {
                AddCharacterView()
            }
        }
    }
    
    private func setActiveCharacter(_ character: PlayerCharacter) {
        // Deactivate all other characters
        for c in characters {
            c.isActive = (c.id == character.id)
        }
    }
}
