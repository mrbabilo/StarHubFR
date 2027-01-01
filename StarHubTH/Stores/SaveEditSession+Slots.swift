import Foundation

/// Un objet créable du sélecteur (B6 plan 2) : l'entrée du catalogue, sa table, sa famille.
struct PickerEntry: Identifiable, Equatable, Sendable {
    let entry: GameCatalog.Entry
    let isBigCraftable: Bool
    /// Venu d'un pack du dossier `Mods` (absent du catalogue du jeu).
    let isMod: Bool
    let category: ItemPickerCategory
    /// Nom affiché et identifiant en minuscules, calculés une fois : le filtre du sélecteur
    /// parcourt des milliers d'entrées à chaque frappe.
    let searchKey: String

    var id: String { (isBigCraftable ? "(BC)" : "(O)") + entry.id }

    init(entry: GameCatalog.Entry, isBigCraftable: Bool, isMod: Bool, category: ItemPickerCategory) {
        self.entry = entry
        self.isBigCraftable = isBigCraftable
        self.isMod = isMod
        self.category = category
        searchKey = entry.displayName.localizedLowercase + "\n" + entry.id.localizedLowercase
    }
}

/// B6 plan 2 — poser un objet neuf dans une case vide, trier le sac ou un coffre. Tout passe par
/// `inventory` / `chests` : le décompte, l'annulation et l'écriture (`SaveDocument.applySlots`)
/// les voient comme toute autre modification.
extension SaveEditSession {
    /// Les objets et gros objets créables du catalogue (champs de création connus, nom non vide),
    /// triés par nom affiché ; vide sans catalogue. Calculé une fois par catalogue.
    var pickableEntries: [PickerEntry] {
        if let pickerCache { return pickerCache }
        guard let catalog else { return [] }
        func entries(_ table: [String: GameCatalog.Entry], game: [String: GameCatalog.Entry]?, big: Bool) -> [PickerEntry] {
            table.values.compactMap { entry in
                guard entry.creation != nil, !entry.displayName.isEmpty else { return nil }
                let isMod = game?[entry.id] == nil
                return PickerEntry(entry: entry, isBigCraftable: big, isMod: isMod,
                                   category: ItemPickerCategory.category(of: entry, isBigCraftable: big, isMod: isMod))
            }
        }
        let all = (entries(catalog.objects, game: gameCatalog?.objects, big: false)
                   + entries(catalog.bigCraftables, game: gameCatalog?.bigCraftables, big: true))
            .sorted { ($0.searchKey, $0.id) < ($1.searchKey, $1.id) }
        pickerCache = all
        return all
    }

    /// Pose `item` dans la case `slot` du sac ; `false` (rien ne change) si la case n'est pas vide
    /// ou si l'objet n'est pas créable.
    @discardableResult
    func place(_ item: NewItem, inBagSlot slot: Int) -> Bool {
        guard let placed = Self.placing(item, at: slot, in: inventory) else { return false }
        inventory[slot] = placed
        return true
    }

    /// Pose `item` dans la case `slot` du coffre `id` (modifiable seulement).
    @discardableResult
    func place(_ item: NewItem, inChest id: String, slot: Int) -> Bool {
        guard let index = chests.firstIndex(where: { $0.id == id }), chests[index].isEditable,
              let placed = Self.placing(item, at: slot, in: chests[index].items) else { return false }
        chests[index].items[slot] = placed
        return true
    }

    /// Range le sac dans l'ordre du jeu ; un sac déjà rangé ne change pas.
    func sortBag() {
        let sorted = InventorySort.sorted(inventory, catalog: catalog)
        if sorted != inventory { inventory = sorted }
    }

    /// Range le coffre `id` (modifiable seulement).
    func sortChest(_ id: String) {
        guard let index = chests.firstIndex(where: { $0.id == id }), chests[index].isEditable else { return }
        let sorted = InventorySort.sorted(chests[index].items, catalog: catalog)
        if sorted != chests[index].items { chests[index].items = sorted }
    }

    /// Cases vides du coffre `id` ; 0 s'il est inconnu ou en lecture seule.
    func freeSlotCount(inChest id: String) -> Int {
        guard let chest = chests.first(where: { $0.id == id }), chest.isEditable else { return 0 }
        return chest.items.filter(\.isEmptySlot).count
    }

    private static func placing(_ item: NewItem, at slot: Int, in items: [InventoryItem]) -> InventoryItem? {
        guard items.indices.contains(slot), items[slot].isEmptySlot else { return nil }
        return InventoryItem.new(slot: slot, from: item)
    }
}

extension InventoryItem {
    /// Une case vide (`xsi:nil` lu, ou vidée).
    var isEmptySlot: Bool { !isObject && itemId.isEmpty && name.isEmpty }
}
