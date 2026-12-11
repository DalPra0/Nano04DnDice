import SwiftUI
import SwiftData

struct CampaignInventoryListView: View {
    @Environment(\.modelContext) private var modelContext
    let campaign: Campaign
    @State private var selectedCategory: ItemCategory?
    @State private var showingEditItem: InventoryItem?
    @State private var itemToDelete: InventoryItem?
    
    var filteredItems: [InventoryItem] {
        if let category = selectedCategory {
            return campaign.inventory.filter { $0.category == category }
        }
        return campaign.inventory.sorted(by: { $0.name < $1.name })
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Category Filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    CategoryFilterButton(
                        title: "All",
                        isSelected: selectedCategory == nil,
                        action: { selectedCategory = nil }
                    )
                    
                    ForEach(ItemCategory.allCases, id: \.self) { category in
                        CategoryFilterButton(
                            title: category.rawValue.capitalized,
                            isSelected: selectedCategory == category,
                            action: { selectedCategory = category }
                        )
                    }
                }
                .padding()
            }
            
            // Items List
            if !filteredItems.isEmpty {
                List {
                    ForEach(filteredItems) { item in
                        InventoryItemRowView(item: item)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                showingEditItem = item
                            }
                    }
                    .onDelete { indexSet in
                        itemToDelete = indexSet.first.map { filteredItems[$0] }
                    }
                }
                .listStyle(.plain)
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "bag")
                        .font(.system(size: 50))
                        .foregroundStyle(.secondary)
                    Text("No Items Yet")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    Text("Add items using the + button")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .confirmDeletion(of: $itemToDelete, title: "Delete item?") { modelContext.delete($0) }
        .sheet(item: $showingEditItem) { item in
            EditInventoryItemView(item: item)
        }
        .enableInjection()
    }
}

struct CategoryFilterButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(Color(.systemGray5)))
                .foregroundStyle(isSelected ? .white : .primary)
                .cornerRadius(8)
        }
    }
}
