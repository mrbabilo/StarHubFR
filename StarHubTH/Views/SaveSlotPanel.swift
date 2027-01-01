import SwiftUI

/// The selected slot of a grid (B6 plan 2): the usual slot editor for an item, an « Add an item »
/// button for an empty slot. `onAdd` opens the item picker for that slot.
struct SaveSlotPanel: View {
    @Binding var items: [InventoryItem]
    let selection: Int?
    let session: SaveEditSession
    @ObservedObject var localization: LocalizationStore
    let onAdd: (Int) -> Void

    var body: some View {
        if let index = selection, items.indices.contains(index) {
            let item = items[index]
            if item.isEmptySlot {
                HStack {
                    Text(localization.L(L10n.Saves.slotEmptyAdd))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button {
                        onAdd(index)
                    } label: {
                        Label(localization.L(L10n.Saves.slotAdd), systemImage: "plus.circle")
                    }
                    .help(localization.L(L10n.Saves.slotAddHint))
                }
            } else {
                SaveSlotRow(item: $items[index], icon: session.icon(item),
                            displayName: session.displayName(item), localization: localization)
            }
        } else {
            Text(localization.L(L10n.Saves.slotPick))
                .font(.callout)
                .foregroundStyle(.secondary)
        }
    }
}
