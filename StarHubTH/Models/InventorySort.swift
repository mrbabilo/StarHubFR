import Foundation

/// Le rangement d'un sac ou d'un coffre « dans l'ordre du jeu » (B6) : outils, armes et autres
/// cases hors objets en tête (ordre relatif gardé), puis les objets par catégorie décroissante,
/// nom, identifiant, qualité décroissante, quantité décroissante ; les cases vides en fin.
/// Aucune pile n'est fusionnée ni modifiée : on ne fait que permuter les mêmes cases.
/// Écart assumé : le nom comparé est le nom affiché (langue du jeu), pas le nom interne anglais
/// que le jeu compare ; l'ordre entre deux objets de même catégorie peut donc différer en français.
enum InventorySort {
    /// Les mêmes cases, permutées ; `slotIndex` est réaffecté à la nouvelle position. La catégorie
    /// vient du catalogue ; sans catalogue ou sans entrée, l'objet passe après les autres objets.
    static func sorted(_ items: [InventoryItem], catalog: GameCatalog?) -> [InventoryItem] {
        let ordered = items.enumerated().sorted { lhs, rhs in
            key(lhs.element, lhs.offset, catalog) < key(rhs.element, rhs.offset, catalog)
        }
        return ordered.enumerated().map { position, pair in
            var item = pair.element
            item.slotIndex = position
            return item
        }
    }

    /// Une clé numérique puis textuelle : on compare `(groupe, -catégorie, nom, id, -qualité, -quantité, rang)`.
    private struct Key: Comparable {
        let group: Int
        let negatedCategory: Int
        let name: String
        let itemId: String
        let negatedQuality: Int
        let negatedStack: Int
        let origin: Int

        static func < (lhs: Key, rhs: Key) -> Bool {
            if lhs.group != rhs.group { return lhs.group < rhs.group }
            if lhs.negatedCategory != rhs.negatedCategory { return lhs.negatedCategory < rhs.negatedCategory }
            if lhs.name != rhs.name { return lhs.name < rhs.name }
            if lhs.itemId != rhs.itemId { return lhs.itemId < rhs.itemId }
            if lhs.negatedQuality != rhs.negatedQuality { return lhs.negatedQuality < rhs.negatedQuality }
            if lhs.negatedStack != rhs.negatedStack { return lhs.negatedStack < rhs.negatedStack }
            return lhs.origin < rhs.origin
        }
    }

    private static func key(_ item: InventoryItem, _ origin: Int, _ catalog: GameCatalog?) -> Key {
        if item.itemId.isEmpty && item.name.isEmpty {
            return Key(group: 2, negatedCategory: 0, name: "", itemId: "", negatedQuality: 0, negatedStack: 0, origin: origin)
        }
        guard item.isObject else {
            return Key(group: 0, negatedCategory: 0, name: "", itemId: "", negatedQuality: 0, negatedStack: 0, origin: origin)
        }
        let entry = catalog?.entry(for: item)
        // Le jeu range −100 (coffres posés) avec −94 ; un objet sans entrée passe après les connus.
        let category = entry.map { $0.category == -100 ? -94 : $0.category } ?? Int.min / 2
        return Key(group: 1, negatedCategory: -category, name: (entry?.displayName ?? item.name).lowercased(),
                   itemId: item.itemId, negatedQuality: -item.quality, negatedStack: -item.stack, origin: origin)
    }
}
