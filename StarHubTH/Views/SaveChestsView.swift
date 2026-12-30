import SwiftUI

/// Native macOS master-detail chest & fridge browser/editor for a save session.
struct SaveChestsView: View {
    @Bindable var session: SaveEditSession
    @ObservedObject var localization: LocalizationStore
    @State private var query = ""
    @State private var selectedId: String?

    private var labels: SaveChest.Labels {
        SaveChest.Labels(chest: localization.L(L10n.Saves.chestDefault),
                         fridge: localization.L(L10n.Saves.chestFridge),
                         junimo: localization.L(L10n.Saves.chestJunimo))
    }

    var body: some View {
        let groups = SaveChestListing.groups(session.chests, matching: query, name: session.displayName)
        let visibleIds = Set(groups.flatMap(\.chests).map(\.id))
        return HStack(spacing: 0) {
            VStack(spacing: 0) {
                searchBar
                if let problem = session.catalogProblem {
                    SaveCatalogProblemLine(problem: problem, localization: localization)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 12)
                        .padding(.bottom, 8)
                }
                Divider()
                if groups.isEmpty {
                    ContentUnavailableView {
                        Label(
                            localization.L(session.chests.isEmpty ? L10n.Saves.chestsEmpty : L10n.Saves.chestsNoMatch),
                            systemImage: session.chests.isEmpty ? "archivebox" : "magnifyingglass"
                        )
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(selection: $selectedId) {
                        ForEach(groups) { group in
                            Section(group.location.isEmpty ? localization.L(L10n.Saves.chestsShared) : group.location) {
                                ForEach(group.chests) { chest in
                                    row(chest).tag(chest.id)
                                }
                            }
                        }
                    }
                    .listStyle(.sidebar)
                }
            }
            .frame(width: 240)

            Divider()

            detail(groups.flatMap(\.chests).first { $0.id == selectedId })
        }
        .onChange(of: visibleIds) { _, ids in
            if let id = selectedId, !ids.contains(id) { selectedId = nil }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField(localization.L(L10n.Saves.chestsSearch), text: $query)
                .textFieldStyle(.plain)
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .iconHelp(localization.L(L10n.Discovery.clearSearch))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.quaternary.opacity(0.6), in: RoundedRectangle(cornerRadius: 7))
        .padding(10)
    }

    private func row(_ chest: SaveChest) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(chest.displayName(labels))
                    .lineLimit(1)
                Text(slotsLine(chest))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            if !chest.isEditable {
                Image(systemName: "lock.fill")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 2)
    }

    private func slotsLine(_ chest: SaveChest) -> String {
        localization.plural(L10n.Saves.chestSlotCount, chest.slotCount) + ", "
            + localization.plural(L10n.Saves.chestUsedCount, chest.occupiedCount)
    }

    private func editableRow(chest index: Int, slot: Int) -> some View {
        let item = session.chests[index].items[slot]
        return HStack(spacing: 10) {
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
                TextField("", value: $session.chests[index].items[slot].stack,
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
                session.chests[index].items[slot] = InventoryItem.empty(slot: slot)
            } label: {
                Image(systemName: "trash")
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
            .iconHelp(localization.L(L10n.Saves.clearSlotHint))
        }
        .padding(.vertical, 2)
    }

    @ViewBuilder
    private func detail(_ chest: SaveChest?) -> some View {
        if let chest {
            let held = chest.items.filter { !$0.name.isEmpty }
            Form {
                Section {
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(chest.displayName(labels))
                                .font(.title3.weight(.semibold))
                            Text(slotsLine(chest))
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if !chest.isEditable {
                            Label(localization.L(chest.readOnlyKey), systemImage: "lock")
                                .font(.callout)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section {
                    if held.isEmpty {
                        Text(localization.L(L10n.Saves.chestAllEmpty))
                            .foregroundStyle(.secondary)
                    } else if chest.isEditable, let index = session.chests.firstIndex(where: { $0.id == chest.id }) {
                        ForEach(chest.items.indices.filter { !chest.items[$0].name.isEmpty }, id: \.self) { slot in
                            editableRow(chest: index, slot: slot)
                        }
                    } else {
                        ForEach(held) { item in
                            HStack(spacing: 10) {
                                ItemIconView(image: session.icon(item))
                                Text(session.displayName(item))
                                    .lineLimit(1)
                                Spacer(minLength: 12)
                                if item.isObject {
                                    Text("× \(item.stack)")
                                        .font(.callout.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ContentUnavailableView {
                Label(localization.L(L10n.Saves.chestPick), systemImage: "archivebox")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
