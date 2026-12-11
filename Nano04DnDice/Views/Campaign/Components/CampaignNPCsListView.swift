import SwiftUI
import SwiftData

struct CampaignNPCsListView: View {
    @Environment(\.modelContext) private var modelContext
    let campaign: Campaign
    @State private var showingEditNPC: NPC?
    @State private var npcToDelete: NPC?
    
    var body: some View {
        Group {
            if !campaign.npcs.isEmpty {
                List {
                    ForEach(campaign.npcs.sorted(by: { $0.name < $1.name })) { npc in
                        NPCRowView(npc: npc)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                showingEditNPC = npc
                            }
                    }
                    .onDelete { indexSet in
                        npcToDelete = indexSet.first.map { campaign.npcs.sorted(by: { $0.name < $1.name })[$0] }
                    }
                }
                .listStyle(.plain)
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "person.3")
                        .font(.system(size: 50))
                        .foregroundStyle(.secondary)
                    Text("No NPCs Yet")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    Text("Add NPCs using the + button")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .confirmDeletion(of: $npcToDelete, title: "Delete NPC?") { modelContext.delete($0) }
        .sheet(item: $showingEditNPC) { npc in
            EditNPCView(npc: npc)
        }
        .enableInjection()
    }
}
