import Foundation

/// Une couleur RGBA 8 bits (`<color>` d'un `ColoredObject`), non prémultipliée.
struct ItemTint: Equatable, Sendable {
    var r: UInt8
    var g: UInt8
    var b: UInt8
    var a: UInt8
}

struct InventoryItem: Identifiable, Equatable {
    let id = UUID()
    var slotIndex: Int
    var itemId: String
    var name: String
    var stack: Int
    var isObject: Bool
    /// `<bigCraftable>` : un Coffre `130` rangé n'est pas le Thon `(O)130`.
    var isBigCraftable: Bool = false
    /// `<quality>` lu (0 si absent) ; valeur inconnue gardée telle quelle (voir `ItemQuality`).
    var quality: Int = 0

    /// Famille d'icône d'une case hors objets (arme, outil, chapeau, meuble…), lue du `xsi:type` ;
    /// `nil` pour un objet, un anneau ou un type inconnu. La case reste non éditable.
    var family: ItemFamily?
    /// `<color>` d'un `ColoredObject` (confiture, vin, fleur séchée) ou `<clothesColor>` d'un
    /// vêtement ; `nil` si absente ou illisible.
    var color: ItemTint?
    /// `<preservedParentSheetIndex>` : l'ingrédient d'un produit (poisson fumé : son icône).
    var preservedId: String?
    /// `<colorSameIndexAsParentSheetIndex>` : la couleur teinte la case de base, sinon la case suivante.
    var tintsBase: Bool = false
    /// Objet neuf posé dans une case lue vide : l'écriture remplace le nœud `xsi:nil` par
    /// `NewItemXML.element` au lieu de modifier un nœud existant. `nil` pour une case lue.
    var created: NewItem?

    /// Seuls les objets simples portent une qualité éditable (pas les gros objets ni les armes).
    var qualityEditable: Bool { isObject && !isBigCraftable }

    // For empty slots
    static func empty(slot: Int) -> InventoryItem {
        InventoryItem(slotIndex: slot, itemId: "", name: "", stack: 0, isObject: false)
    }
}
