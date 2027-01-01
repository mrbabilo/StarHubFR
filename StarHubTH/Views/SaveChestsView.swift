import SwiftUI

/// Native macOS master-detail chest & fridge browser/editor for a save session.
struct SaveChestsView: View {
    @Bindable var session: SaveEditSession
    @ObservedObject var localization: LocalizationStore
    @State private var query = ""
    @State private var selectedId: String?
    @State private var selectedSlot: Int?
    @State private var pickerSlot: PickerSlot?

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
                SaveModsLoadingLine(session: session, localization: localization)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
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
        .onChange(of: selectedId) { _, _ in selectedSlot = nil }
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

    /// Grid, selected slot and « Sort » of an editable chest (B6 plan 2); full chest: a line says so.
    @ViewBuilder
    private func editableSlots(chest index: Int) -> some View {
        let chest = session.chests[index]
        HStack {
            if session.freeSlotCount(inChest: chest.id) == 0 {
                Text(localization.L(L10n.Saves.chestFull))
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            SaveSortButton(localization: localization) {
                selectedSlot = nil
                session.sortChest(chest.id)
            }
        }
        SaveSlotGrid(items: chest.items, selection: $selectedSlot, session: session, localization: localization)
        SaveSlotPanel(items: $session.chests[index].items, selection: selectedSlot, session: session,
                      localization: localization) {
            pickerSlot = PickerSlot(index: $0)
        }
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
                    if chest.isEditable, let index = session.chests.firstIndex(where: { $0.id == chest.id }) {
                        editableSlots(chest: index)
                    } else if held.isEmpty {
                        Text(localization.L(L10n.Saves.chestAllEmpty))
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(held) { item in
                            HStack(spacing: 10) {
                                ItemIconView(image: session.icon(item), quality: item.qualityEditable ? item.quality : 0)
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
            // Posée sur le détail, pas dans une ligne du formulaire que la liste recycle.
            .sheet(item: $pickerSlot) { slot in
                SaveItemPicker(session: session, localization: localization) {
                    session.place($0, inChest: chest.id, slot: slot.index)
                }
            }
        } else {
            ContentUnavailableView {
                Label(localization.L(L10n.Saves.chestPick), systemImage: "archivebox")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
