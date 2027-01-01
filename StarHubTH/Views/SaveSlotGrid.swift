import SwiftUI

/// The backpack or a chest as a grid of illustrated slots (B6 plan 2): about twelve per row at a
/// comfortable width, fewer at 560 pt. Lazy, one view per slot, never a container per row.
struct SaveSlotGrid: View {
    let items: [InventoryItem]
    @Binding var selection: Int?
    let session: SaveEditSession
    @ObservedObject var localization: LocalizationStore

    private let columns = [GridItem(.adaptive(minimum: 40, maximum: 48), spacing: 4)]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 4) {
            ForEach(items.indices, id: \.self) { index in
                cell(items[index], index: index)
            }
        }
    }

    private func cell(_ item: InventoryItem, index: Int) -> some View {
        let selected = selection == index
        return Button {
            selection = selected ? nil : index
        } label: {
            ZStack(alignment: .bottomTrailing) {
                if item.isEmptySlot {
                    Image(systemName: "plus")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ItemIconView(image: session.icon(item), quality: item.qualityEditable ? item.quality : 0)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    if item.isObject && item.stack > 1 {
                        Text("\(item.stack)")
                            .font(.caption2.monospacedDigit().weight(.semibold))
                            .padding(.horizontal, 2)
                            .background(.background.opacity(0.7), in: RoundedRectangle(cornerRadius: 3))
                    }
                }
            }
            .frame(width: 40, height: 40)
            .background(RoundedRectangle(cornerRadius: 5).fill(.quaternary.opacity(item.isEmptySlot ? 0.3 : 0.6)))
            .overlay {
                RoundedRectangle(cornerRadius: 5)
                    .strokeBorder(selected ? Color.accentColor : Color.secondary.opacity(0.35),
                                  style: StrokeStyle(lineWidth: selected ? 2 : 1, dash: item.isEmptySlot ? [3, 2] : []))
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(item.isEmptySlot ? localization.L(L10n.Saves.slotEmptyAdd) : session.displayName(item))
        .accessibilityLabel(item.isEmptySlot ? localization.L(L10n.Saves.slotEmptyAdd) : session.displayName(item))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
