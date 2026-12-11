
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

struct PDFShareSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var showingActivityView = false
    
    var pdfURL: URL? {
        if let url = Bundle.main.url(forResource: "5E_CharacterSheet_Fillable", withExtension: "pdf", subdirectory: "Resources/CharacterSheetModel") {
            return url
        }
        return Bundle.main.url(forResource: "5E_CharacterSheet_Fillable", withExtension: "pdf")
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.tint)
                
                Text("D&D 5E Character Sheet")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Official fillable PDF character sheet")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                
                if pdfURL != nil {
                    Button(action: {
                        showingActivityView = true
                    }) {
                        Label("Download PDF", systemImage: "arrow.down.circle.fill")
                            .font(.headline)
                            .foregroundStyle(ThemeManager.shared.currentTheme.onAccent)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.tint)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                } else {
                    Text("PDF file not found")
                        .foregroundStyle(.red)
                        .font(.caption)
                }
            }
            .padding()
            .navigationTitle("Character Sheet PDF")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .sheet(isPresented: $showingActivityView) {
                if let url = pdfURL {
                    ActivityViewController(activityItems: [url])
                }
            }
        }
    }
}

struct ActivityViewController: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
