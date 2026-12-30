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
            SaveModsLoadingLine(session: session, localization: localization)
            ForEach(session.inventory.indices, id: \.self) { index in
                let item = session.inventory[index]
                if item.isObject || !item.name.isEmpty {
                    SaveSlotRow(item: $session.inventory[index], icon: session.icon(item),
                                displayName: session.displayName(item), localization: localization)
                }
            }
        }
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
