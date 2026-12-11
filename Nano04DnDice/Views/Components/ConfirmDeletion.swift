import SwiftUI

extension View {
    /// Asks before deleting whatever `pending` holds.
    func confirmDeletion<Item>(
        of pending: Binding<Item?>,
        title: String,
        message: String = "This action cannot be undone.",
        perform: @escaping (Item) -> Void
    ) -> some View {
        confirmationDialog(
            title,
            isPresented: Binding(get: { pending.wrappedValue != nil }, set: { if !$0 { pending.wrappedValue = nil } }),
            titleVisibility: .visible,
            presenting: pending.wrappedValue
        ) { item in
            Button("Delete", role: .destructive) { perform(item) }
        } message: { _ in
            Text(message)
        }
    }
}
