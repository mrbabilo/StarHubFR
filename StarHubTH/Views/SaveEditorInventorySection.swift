import SwiftUI

/// Quantity formatter shared by backpack and chest editors (integers >= 1).
enum SlotQuantityFormat {
    @MainActor static let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.minimum = 1
        formatter.allowsFloats = false
        return formatter
    }()
}

/// Farmer backpack section inside the grouped Form editor.
struct SaveEditorInventorySection: View {
    @Bindable var session: SaveEditSession
    @ObservedObject var localization: LocalizationStore

    var body: some View {
        Section(localization.L(L10n.Saves.inventoryEditor)) {
            if let problem = session.catalogProblem {
                SaveCatalogProblemLine(problem: problem, localization: localization)
            }
            ForEach(session.inventory.indices, id: \.self) { index in
                let item = session.inventory[index]
                if item.isObject || !item.name.isEmpty {
                    HStack(spacing: 10) {
                        ItemIconView(image: session.icon(item))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(session.displayName(item))
                                .lineLimit(1)
                            if !item.itemId.isEmpty {
                                Text(String(format: localization.L(L10n.Saves.labelValue), localization.L(L10n.Saves.itemId), item.itemId))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer(minLength: 12)
                        if item.isObject {
                            Text(localization.L(L10n.Saves.itemQuantity))
                                .font(.callout)
                                .foregroundStyle(.secondary)
                            TextField("", value: $session.inventory[index].stack,
                                      formatter: SlotQuantityFormat.formatter)
                                .labelsHidden()
                                .textFieldStyle(.roundedBorder)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 72)
                        } else {
                            Text(localization.L(L10n.Saves.nonObject))
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                        Button(role: .destructive) {
                            session.inventory[index] = InventoryItem.empty(slot: index)
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(.borderless)
                        .foregroundStyle(.secondary)
                        .iconHelp(localization.L(L10n.Saves.clearSlotHint))
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }
}

/// Single-line notice explaining why localized game item names are unavailable.
struct SaveCatalogProblemLine: View {
    let problem: CatalogProblem
    @ObservedObject var localization: LocalizationStore

    var body: some View {
        Label(text, systemImage: "exclamationmark.triangle")
            .font(.callout)
            .foregroundStyle(.secondary)
    }

    private var text: String {
        switch problem {
        case .gameNotFound: localization.L(L10n.Saves.catalogGameNotFound)
        case .unreadable(let file): String(format: localization.L(L10n.Saves.catalogUnreadable), file)
        }
    }
}
