import Foundation
import Testing
@testable import StarHubTHCore

/// **B6 plan 2, tâche 3.** Le nœud d'un objet neuf : champs pris au catalogue, bornes de quantité
/// et de qualité. Champs relevés sur `Zofia` et dans `StardewValley.Object` décompilé (1.6.15).
struct NewItemXMLTests {
    static let strawberry = GameCatalog.Entry(id: "400", displayName: "Fraise", texture: nil, spriteIndex: 400, category: -79,
                                              creation: .init(name: "Strawberry", type: "Basic", price: 120, edibility: 20))
    static let keg = GameCatalog.Entry(id: "12", displayName: "Tonneau", texture: nil, spriteIndex: 12, category: -9,
                                       creation: .init(name: "Keg", type: "Crafting", price: 50, fragility: 0,
                                                       canBePlacedOutdoors: true, canBePlacedIndoors: true, isLamp: false))

    private static func child(_ node: XMLElement?, _ name: String) -> String? {
        node?.elements(forName: name).first?.stringValue
    }

    @Test func objectNodeCarriesCatalogFields() {
        let node = NewItemXML.element(for: NewItem(entry: Self.strawberry, isBigCraftable: false, stack: 5, quality: 2))
        #expect(node?.attribute(forName: "xsi:type")?.stringValue == "Object")
        #expect(Self.child(node, "itemId") == "400")
        #expect(Self.child(node, "name") == "Strawberry")
        #expect(Self.child(node, "stack") == "5")
        #expect(Self.child(node, "quality") == "2")
        #expect(Self.child(node, "category") == "-79")
        #expect(Self.child(node, "price") == "120")
        #expect(Self.child(node, "edibility") == "20")
        #expect(Self.child(node, "type") == "Basic")
        #expect(Self.child(node, "parentSheetIndex") == "400")
        #expect(Self.child(node, "bigCraftable") == "false")
        #expect(Self.child(node, "setOutdoors") == "false")
    }

    @Test func bigCraftableNode() {
        let node = NewItemXML.element(for: NewItem(entry: Self.keg, isBigCraftable: true, stack: 1, quality: 4))
        #expect(Self.child(node, "bigCraftable") == "true")
        #expect(Self.child(node, "type") == "Crafting")
        #expect(Self.child(node, "category") == "-9")
        #expect(Self.child(node, "edibility") == "-300")
        #expect(Self.child(node, "setOutdoors") == "true")
        // Un gros objet ne porte pas de qualité.
        #expect(Self.child(node, "quality") == "0")
    }

    @Test func boundsOnStackAndQuality() {
        #expect(Self.child(NewItemXML.element(for: NewItem(entry: Self.strawberry, isBigCraftable: false, stack: 0, quality: 0)), "stack") == "1")
        #expect(Self.child(NewItemXML.element(for: NewItem(entry: Self.strawberry, isBigCraftable: false, stack: 5000, quality: 0)), "stack") == "999")
        #expect(Self.child(NewItemXML.element(for: NewItem(entry: Self.strawberry, isBigCraftable: false, stack: 1, quality: 3)), "quality") == "0")
    }

    @Test func entryWithoutCreationIsNotCreatable() {
        let bare = GameCatalog.Entry(id: "X", displayName: "X", texture: nil, spriteIndex: 0, category: 0)
        #expect(NewItemXML.element(for: NewItem(entry: bare, isBigCraftable: false, stack: 1, quality: 0)) == nil)
        #expect(InventoryItem.new(slot: 0, from: NewItem(entry: bare, isBigCraftable: false, stack: 1, quality: 0)) == nil)
    }

    @Test func gameTablesFillCreation() {
        let catalog = GameCatalog.build(
            objects: GameCatalogTests.table([("24", .object(["Name": .string("Parsnip"), "DisplayName": .string("Panais"),
                                                              "Type": .string("Basic"), "Category": .int(-75), "Price": .int(35),
                                                              "Edibility": .int(10), "SpriteIndex": .int(24)]))]),
            bigCraftables: GameCatalogTests.table([("12", .object(["Name": .string("Keg"), "Price": .int(50),
                                                                    "CanBePlacedOutdoors": .bool(false), "IsLamp": .bool(false)]))]),
            language: "fr") { _ in nil }
        #expect(catalog.objects["24"]?.creation == GameCatalog.Creation(name: "Parsnip", type: "Basic", price: 35, edibility: 10))
        #expect(catalog.bigCraftables["12"]?.creation?.type == "Crafting")
        #expect(catalog.bigCraftables["12"]?.creation?.canBePlacedOutdoors == false)
        #expect(catalog.bigCraftables["12"]?.creation?.canBePlacedIndoors == true)
    }

    /// Revue finale plan 2, Important 3 : ce que le jeu crée dans une autre classe n'est pas créable.
    @Test func dedicatedClassesAreNotCreatable() {
        func object(_ type: String, tags: [String] = []) -> XnbValue {
            .object(["Name": .string("X"), "Type": .string(type), "Category": .int(0),
                     "ContextTags": .list(tags.map(XnbValue.string))])
        }
        let catalog = GameCatalog.build(
            objects: GameCatalogTests.table([("517", object("Ring")), ("93", object("Crafting", tags: ["torch_item"])),
                                             ("812", object("Basic")), ("880", object("Basic")), ("24", object("Basic"))]),
            bigCraftables: GameCatalogTests.table([("221", .object(["Name": .string("Pedestal")])),
                                                   ("130", .object(["Name": .string("Chest")]))]),
            language: "fr") { _ in nil }
        #expect(catalog.objects["517"]?.creation == nil)
        #expect(catalog.objects["93"]?.creation == nil)
        #expect(catalog.objects["812"]?.creation == nil)
        #expect(catalog.objects["880"]?.creation == nil)
        #expect(catalog.objects["24"]?.creation != nil)
        #expect(catalog.bigCraftables["221"]?.creation == nil)
        // Un coffre en sac est un `Object` : créable.
        #expect(catalog.bigCraftables["130"]?.creation != nil)
    }
}
