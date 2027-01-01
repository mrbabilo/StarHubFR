import Foundation

/// Le sac du fermier principal, lu et modifié dans l'arbre de la partie
/// (`<SaveGame>/<player>/<items>`, une case par `<Item>`). Les coffres
/// (`SaveDocument+Chests`) réutilisent la lecture et l'écriture d'une liste de cases.
extension SaveDocument {
    private var itemNodes: [XMLElement]? {
        player?.elements(forName: "items").first?.elements(forName: "Item")
    }

    /// Les cases du sac, `nil` si la partie n'en porte pas.
    func inventory() -> [InventoryItem]? {
        itemNodes.map(Self.slots)
    }

    /// Pose les cases modifiées du sac et des coffres (`id` → cases), tout ou rien. Chaque case doit
    /// encore porter l'objet lu (`holdsSameItem`) — sinon, ou si un coffre lu a disparu, la partie a
    /// changé depuis la lecture : `.changedOnDisk`, même après un écrasement confirmé. Pas de sac,
    /// coffre en lecture seule : `.malformed`. Rien n'est posé tant que tout n'est pas vérifié.
    func applySlots(bag: [SlotEdit]?, chests: [String: [SlotEdit]]?) throws(Failure) {
        var targets: [(edits: [SlotEdit], nodes: [XMLElement])] = []
        if let bag {
            guard let nodes = itemNodes else { throw .malformed }
            targets.append((bag, nodes))
        }
        if let chests { targets += try chestTargets(chests) }
        for target in targets {
            let now = Self.slots(target.nodes)
            // La case porte encore ce qui a été lu : un objet neuf ne remplace donc qu'une case lue
            // vide, vidée par l'utilisateur, ou dont l'objet part ailleurs dans le même tri.
            for edit in target.edits {
                guard now.indices.contains(edit.read.slotIndex), now[edit.read.slotIndex].holdsSameItem(as: edit.read)
                else { throw .changedOnDisk }
            }
            for (to, from) in Self.moves(target.edits) {
                guard target.nodes.indices.contains(from), target.nodes[to].parent is XMLElement else { throw .malformed }
            }
        }
        for target in targets {
            let nodes = Self.move(target.edits, in: target.nodes)
            Self.apply(target.edits.map(\.edited), to: nodes)
        }
    }

    /// Les cases déplacées (tri) : rang d'arrivée → rang d'origine. Une case arrive d'ailleurs quand
    /// l'objet édité porte l'`id` d'une case lue à un autre rang ; les `InventoryItem` d'une lecture
    /// gardent leur `id`, un tri ne fait que les permuter.
    private static func moves(_ edits: [SlotEdit]) -> [Int: Int] {
        let origin = Dictionary(edits.map { ($0.read.id, $0.read.slotIndex) }, uniquingKeysWith: { a, _ in a })
        var moves: [Int: Int] = [:]
        for edit in edits where edit.edited.id != edit.read.id {
            if let from = origin[edit.edited.id], from != edit.read.slotIndex { moves[edit.read.slotIndex] = from }
        }
        return moves
    }

    /// Pose à chaque rang d'arrivée une copie du nœud d'origine, entier (`modData` compris). Toutes
    /// les copies sont prises **avant** le premier remplacement : une permutation forme des cycles.
    /// Rend la liste des nœuds après déplacement, où `apply` pose ensuite les champs modifiés.
    private static func move(_ edits: [SlotEdit], in nodes: [XMLElement]) -> [XMLElement] {
        let moves = moves(edits)
        guard !moves.isEmpty else { return nodes }
        var copies: [Int: XMLElement] = [:]
        for from in Set(moves.values) where nodes.indices.contains(from) {
            if let copy = nodes[from].copy() as? XMLElement { copies[from] = copy }
        }
        var result = nodes
        // Rangs et parents vérifiés par `applySlots` avant toute écriture.
        for (to, from) in moves {
            guard let copy = copies[from]?.copy() as? XMLElement,
                  let parent = nodes[to].parent as? XMLElement else { continue }
            parent.replaceChild(at: nodes[to].index, with: copy)
            result[to] = copy
        }
        return result
    }

    /// Une case par nœud `<Item>` (`<items>` d'un sac ou d'un coffre, `ArrayOfItem` d'un inventaire global).
    static func slots(_ nodes: [XMLElement]) -> [InventoryItem] {
        nodes.enumerated().map { index, node in
            let xsiType = node.attribute(forName: "xsi:type")?.stringValue ?? ""
            func child(_ name: String) -> String? { node.elements(forName: name).first?.stringValue }
            let bigCraftable = child("bigCraftable") == "true"
            if xsiType == "Object" || xsiType == "ColoredObject" {
                var item = InventoryItem(slotIndex: index, itemId: child("itemId") ?? "Unknown", name: child("name") ?? "Unknown",
                                         stack: Int(child("stack") ?? "1") ?? 1, isObject: true, isBigCraftable: bigCraftable,
                                         quality: Int(child("quality") ?? "0") ?? 0)
                item.preservedId = child("preservedParentSheetIndex").flatMap { $0.isEmpty ? nil : $0 }
                if xsiType == "ColoredObject" {
                    item.color = tint(of: node.elements(forName: "color").first)
                    item.tintsBase = child("colorSameIndexAsParentSheetIndex") == "true"
                }
                return item
            }
            if node.attribute(forName: "xsi:nil")?.stringValue == "true" { return InventoryItem.empty(slot: index) }
            // Armes, anneaux… : nom affiché seulement, jamais réécrits.
            let name = child("name") ?? xsiType
            let displayName = name.isEmpty ? (xsiType.isEmpty ? "Unknown Item" : xsiType) : name
            var item = InventoryItem(slotIndex: index, itemId: child("itemId") ?? "", name: displayName, stack: 1,
                                     isObject: false, isBigCraftable: bigCraftable)
            item.family = family(xsiType: xsiType, clothesType: child("clothesType"))
            if xsiType == "Clothing" { item.color = tint(of: node.elements(forName: "clothesColor").first) }
            return item
        }
    }

    /// La famille d'icône d'un `xsi:type` ; un vêtement se range par son `clothesType`.
    private static func family(xsiType: String, clothesType: String?) -> ItemFamily? {
        switch xsiType {
        case "MeleeWeapon", "Slingshot": return .weapon
        case "Axe", "Hoe", "Pickaxe", "WateringCan", "FishingRod", "GenericTool", "MilkPail", "Pan", "Shears", "Wand":
            return .tool
        case "Hat": return .hat
        // Un anneau combiné se dessine de ses deux anneaux : pas d'icône plutôt qu'une fausse.
        case "Ring", "Torch": return .objectSprite
        case "Boots": return .boots
        case "Furniture", "StorageFurniture", "BedFurniture", "FishTankFurniture", "TV": return .furniture
        case "Clothing":
            switch clothesType {
            case "SHIRT": return .shirt
            case "PANTS": return .pants
            default: return nil
            }
        default: return nil
        }
    }

    /// La couleur d'un `<color>` ; `nil` si un canal manque ou sort de 0…255.
    private static func tint(of node: XMLElement?) -> ItemTint? {
        func channel(_ name: String) -> UInt8? { node?.elements(forName: name).first?.stringValue.flatMap { UInt8($0) } }
        guard let r = channel("R"), let g = channel("G"), let b = channel("B"), let a = channel("A") else { return nil }
        return ItemTint(r: r, g: g, b: b, a: a)
    }

    /// Quantité (au moins 1 : 0 ou moins ne s'écrit pas) et identifiant d'un objet, case vidée pour un objet sans nom.
    static func apply(_ items: [InventoryItem], to nodes: [XMLElement]) {
        for item in items where nodes.indices.contains(item.slotIndex) {
            let node = nodes[item.slotIndex]
            if let created = item.created {
                // Remplacé en place (même parent, même rang) : la liste garde sa longueur. Nœud
                // vide ou dont l'objet part ailleurs : vérifié par `applySlots`.
                // Quantité et qualité éditées dans le panneau après la pose : celles de la case.
                var placed = created
                placed.stack = item.stack
                placed.quality = item.quality
                guard let parent = node.parent as? XMLElement,
                      let element = NewItemXML.element(for: placed) else { continue }
                parent.replaceChild(at: node.index, with: element)
            } else if item.isObject {
                // Rien n'est réécrit qui n'a pas changé : un nœud déplacé par un tri garde ses octets.
                let element = node.elements(forName: "stack").first
                if item.stack != (Int(element?.stringValue ?? "1") ?? 1) {
                    let stack = "\(max(1, item.stack))"
                    if let element {
                        element.stringValue = stack
                    } else {
                        node.addChild(XMLElement(name: "stack", stringValue: stack))
                    }
                }
                if let id = node.elements(forName: "itemId").first, id.stringValue != item.itemId {
                    id.stringValue = item.itemId
                }
                writeQuality(item, to: node)
            } else if item.name.isEmpty {
                node.setChildren(nil)
                if let empty = XMLNode.attribute(withName: "xsi:nil", stringValue: "true") as? XMLNode {
                    node.attributes = [empty]
                }
            }
        }
    }

    /// Une case vide : `<Item xsi:nil="true" />`.
    static func isNil(_ node: XMLElement) -> Bool {
        node.attribute(forName: "xsi:nil")?.stringValue == "true"
    }

    /// `<quality>` posé seulement s'il diffère de la lecture (absent = 0) : une case dont seule la
    /// quantité change ne gagne pas d'élément, une valeur inconnue non touchée reste intacte.
    private static func writeQuality(_ item: InventoryItem, to node: XMLElement) {
        guard item.qualityEditable else { return }
        let element = node.elements(forName: "quality").first
        guard item.quality != (Int(element?.stringValue ?? "0") ?? 0) else { return }
        if let element {
            element.stringValue = "\(item.quality)"
        } else {
            node.addChild(XMLElement(name: "quality", stringValue: "\(item.quality)"))
        }
    }
}
