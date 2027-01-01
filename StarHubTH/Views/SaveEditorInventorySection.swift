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
    @State private var selection: Int?
    @State private var pickerSlot: PickerSlot?

    var body: some View {
        Section {
            if let problem = session.catalogProblem {
                SaveCatalogProblemLine(problem: problem, localization: localization)
            }
            SaveModsLoadingLine(session: session, localization: localization)
            SaveSlotGrid(items: session.inventory, selection: $selection, session: session, localization: localization)
            SaveSlotPanel(items: $session.inventory, selection: selection, session: session, localization: localization) {
                pickerSlot = PickerSlot(index: $0)
            }
        } header: {
            HStack {
                Text(localization.L(L10n.Saves.inventoryEditor))
                Spacer()
                SaveSortButton(localization: localization) {
                    selection = nil
                    session.sortBag()
                }
            }
        }
        .sheet(item: $pickerSlot) { slot in
            SaveItemPicker(session: session, localization: localization) { session.place($0, inBagSlot: slot.index) }
        }
    }
}

/// The slot an item picker was opened for (sheet identity).
struct PickerSlot: Identifiable {
    let index: Int
    var id: Int { index }
}

/// « Sort » with its icon; icon alone (tooltip kept) when the row is narrow.
struct SaveSortButton: View {
    @ObservedObject var localization: LocalizationStore
    let action: () -> Void

    var body: some View {
        AdaptiveLabels {
            Button(action: action) {
                Label(localization.L(L10n.Saves.sort), systemImage: "arrow.up.arrow.down")
            }
            .help(localization.L(L10n.Saves.sortHint))
        }
        .fixedSize()
    }
}

/// Shown while the mods' items are still being read (about a minute the first
/// time); mod items have no name or icon until it finishes.
struct SaveModsLoadingLine: View {
    let session: SaveEditSession
    @ObservedObject var localization: LocalizationStore

    var body: some View {
        if !session.modsLoaded && session.catalogProblem == nil {
            HStack(spacing: 6) {
                ProgressView().controlSize(.small)
                Text(localization.L(L10n.Saves.modItemsLoading))
            }
            .font(.callout)
            .foregroundStyle(.secondary)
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
