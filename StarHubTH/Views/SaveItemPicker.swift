import SwiftUI

/// The item picker sheet (B6 plan 2): search by name or ID, filter by category, quantity and
/// quality, then « Add ». Filters `session.pickableEntries` in memory: opening it reads nothing.
struct SaveItemPicker: View {
    let session: SaveEditSession
    @ObservedObject var localization: LocalizationStore
    let onPlace: (NewItem) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var query = ""
    @State private var category: ItemPickerCategory = .all
    @State private var selectedId: String?
    @State private var stack = 1
    @State private var quality = 0

    private var entries: [PickerEntry] {
        let needle = query.trimmingCharacters(in: .whitespaces).localizedLowercase
        return session.pickableEntries.filter { entry in
            (category == .all || entry.category == category)
                && (needle.isEmpty || entry.entry.displayName.localizedLowercase.contains(needle)
                    || entry.entry.id.localizedLowercase.contains(needle))
        }
    }

    private var selected: PickerEntry? {
        session.pickableEntries.first { $0.id == selectedId }
    }

    var body: some View {
        let shown = entries
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Text(localization.L(L10n.Saves.pickerTitle))
                    .font(.title3.weight(.semibold))
                HStack(spacing: 8) {
                    TextField(localization.L(L10n.Saves.pickerSearch), text: $query)
                        .textFieldStyle(.roundedBorder)
                    Picker(localization.L(L10n.Saves.pickerCategory), selection: $category) {
                        ForEach(ItemPickerCategory.allCases, id: \.self) { category in
                            Text(localization.L(category.localizedKey)).tag(category)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .fixedSize()
                    .help(localization.L(L10n.Saves.pickerCategory))
                }
            }
            .padding(12)
            Divider()
            if shown.isEmpty {
                ContentUnavailableView {
                    Label(localization.L(L10n.Saves.pickerNothingFound), systemImage: "magnifyingglass")
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(shown, selection: $selectedId) { entry in
                    row(entry).tag(entry.id)
                }
                .listStyle(.inset)
            }
            Divider()
            footer
                .padding(12)
        }
        .frame(minWidth: 460, idealWidth: 520, minHeight: 420, idealHeight: 560)
        .onChange(of: selectedId) { _, _ in
            if selected?.isBigCraftable == true { quality = 0 }
        }
    }

    private func row(_ entry: PickerEntry) -> some View {
        let probe = InventoryItem(slotIndex: 0, itemId: entry.entry.id, name: entry.entry.displayName, stack: 1,
                                  isObject: true, isBigCraftable: entry.isBigCraftable)
        return HStack(spacing: 10) {
            ItemIconView(image: session.icon(probe))
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.entry.displayName)
                    .lineLimit(1)
                Text(entry.entry.id)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            if entry.isMod {
                Image(systemName: "puzzlepiece.extension")
                    .foregroundStyle(.secondary)
                    .iconHelp(localization.L(L10n.Saves.pickerModHint))
            }
        }
        .padding(.vertical, 1)
    }

    private var footer: some View {
        HStack(spacing: 8) {
            Text(localization.L(L10n.Saves.pickerQuantity))
                .foregroundStyle(.secondary)
            TextField("", value: $stack, formatter: SlotQuantityFormat.formatter)
                .labelsHidden()
                .textFieldStyle(.roundedBorder)
                .multilineTextAlignment(.trailing)
                .frame(width: 64)
            if selected?.isBigCraftable != true {
                Picker(localization.L(L10n.Saves.itemQuality), selection: $quality) {
                    Text(localization.L(L10n.Saves.qualityNormal)).tag(ItemQuality.normal.rawValue)
                    Text(localization.L(L10n.Saves.qualitySilver)).tag(ItemQuality.silver.rawValue)
                    Text(localization.L(L10n.Saves.qualityGold)).tag(ItemQuality.gold.rawValue)
                    Text(localization.L(L10n.Saves.qualityIridium)).tag(ItemQuality.iridium.rawValue)
                }
                .labelsHidden()
                .pickerStyle(.menu)
                .fixedSize()
                .help(localization.L(L10n.Saves.itemQuality))
            }
            Spacer()
            Button(localization.L(L10n.Saves.cancel), role: .cancel) { dismiss() }
                .keyboardShortcut(.cancelAction)
            Button(localization.L(L10n.Saves.pickerPlace)) {
                guard let selected else { return }
                onPlace(NewItem(entry: selected.entry, isBigCraftable: selected.isBigCraftable, stack: stack, quality: quality))
                dismiss()
            }
            .keyboardShortcut(.defaultAction)
            .disabled(selected == nil)
        }
    }
}
