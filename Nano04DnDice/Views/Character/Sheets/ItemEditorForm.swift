import SwiftUI

/// Shared frame for the attack, spell and trait editors: nothing changes until "Save".
struct ItemEditorForm<Content: View>: View {
    let title: String
    let canSave: Bool
    let onSave: () -> Void
    var onDelete: (() -> Void)?
    @ViewBuilder let content: Content
    
    @Environment(\.dismiss) private var dismiss
    @State private var confirmingDelete = false
    
    var body: some View {
        NavigationStack {
            Form {
                content
                
                if let onDelete {
                    Section {
                        Button("Delete", systemImage: "trash", role: .destructive) { confirmingDelete = true }
                            .confirmationDialog("Delete?", isPresented: $confirmingDelete) {
                                Button("Delete", role: .destructive) {
                                    onDelete()
                                    dismiss()
                                }
                            } message: {
                                Text("This action cannot be undone.")
                            }
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }
}
