import Foundation

/// Un objet neuf choisi dans le sélecteur (B6 plan 2) : objet `(O)` ou gros objet `(BC)` du
/// catalogue, jamais outil, arme, vêtement ni meuble. Aromatisés reportés (aucun XML relevé).
struct NewItem: Equatable, Sendable {
    let entry: GameCatalog.Entry
    let isBigCraftable: Bool
    var stack: Int
    var quality: Int

    /// Quantité bornée à `1…999` ; qualité `{0,1,2,4}` pour un objet simple, `0` sinon.
    var writtenStack: Int { min(999, max(1, stack)) }
    var writtenQuality: Int { !isBigCraftable && ItemQuality(rawValue: quality) != nil ? quality : 0 }
}

/// Le nœud `<Item xsi:type="Object">` d'un objet neuf, dans l'ordre des éléments relevé sur une
/// partie réelle (`notes-xml-objet-neuf.md`). Le jeu relit la partie avec le constructeur vide
/// `Object()` sans rien recalculer : nom, catégorie, prix, comestibilité et type viennent donc
/// du catalogue (`GameCatalog.Creation`).
enum NewItemXML {
    /// `nil` si l'entrée n'a pas de champs de création : l'objet n'est pas créable.
    static func element(for item: NewItem) -> XMLElement? {
        guard let creation = item.entry.creation else { return nil }
        let big = item.isBigCraftable
        let node = XMLElement(name: "Item")
        if let type = XMLNode.attribute(withName: "xsi:type", stringValue: "Object") as? XMLNode {
            node.addAttribute(type)
        }
        func add(_ name: String, _ value: String) { node.addChild(XMLElement(name: name, stringValue: value)) }
        func add(_ name: String, _ value: Bool) { add(name, value ? "true" : "false") }
        func point(_ name: String, _ fields: [String] = ["X", "Y"]) -> XMLElement {
            let element = XMLElement(name: name)
            for field in fields { element.addChild(XMLElement(name: field, stringValue: "0")) }
            return element
        }
        add("isLostItem", false)
        add("category", "\(item.entry.category)")
        add("hasBeenInInventory", false)
        add("name", creation.name)
        add("parentSheetIndex", "\(item.entry.spriteIndex)")
        add("itemId", item.entry.id)
        add("specialItem", false)
        add("isRecipe", false)
        add("quality", "\(item.writtenQuality)")
        add("stack", "\(item.writtenStack)")
        add("SpecialVariable", "0")
        node.addChild(point("tileLocation"))
        add("owner", "0")
        if let type = creation.type { add("type", type) }
        add("canBeSetDown", true)
        add("canBeGrabbed", true)
        add("isSpawnedObject", false)
        add("questItem", false)
        add("isOn", true)
        add("fragility", "\(big ? creation.fragility : 0)")
        add("price", "\(creation.price)")
        add("edibility", "\(big ? -300 : creation.edibility)")
        add("bigCraftable", big)
        add("setOutdoors", big && creation.canBePlacedOutdoors)
        add("setIndoors", big && creation.canBePlacedIndoors)
        add("readyForHarvest", false)
        add("showNextIndex", false)
        add("flipped", false)
        add("isLamp", big && creation.isLamp)
        add("minutesUntilReady", "0")
        let box = point("boundingBox", ["X", "Y", "Width", "Height"])
        box.addChild(point("Location"))
        box.addChild(point("Size"))
        node.addChild(box)
        node.addChild(point("scale"))
        add("uses", "0")
        add("destroyOvernight", false)
        return node
    }
}

extension InventoryItem {
    /// La case `slot` garnie d'un objet neuf, telle que `SaveDocument.slots` la relira ; `nil` si
    /// l'entrée n'est pas créable.
    static func new(slot: Int, from item: NewItem) -> InventoryItem? {
        guard let creation = item.entry.creation else { return nil }
        var created = InventoryItem(slotIndex: slot, itemId: item.entry.id, name: creation.name,
                                    stack: item.writtenStack, isObject: true, isBigCraftable: item.isBigCraftable,
                                    quality: item.writtenQuality)
        created.created = item
        return created
    }
}
