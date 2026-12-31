import Foundation
import Testing
@testable import StarHubTHCore

/// **B6 inventaire, restes du plan 1.** Teinte des vêtements (`clothesColor` : masque de
/// chemise, base de pantalon), anneaux et torches dessinés comme des objets, poisson fumé
/// voilé sur l'icône de son poisson, index d'outil absent sans icône. Règles relevées chez
/// colecrouter (`item-presentation.ts`, MIT, `eecd0c2`). Planches fabriquées : un pixel vaut
/// (x, y, 0, 255) tronqués à l'octet.
struct ItemIconLayersTests {
    private static func typed(_ rows: [(String, [String: XnbValue])]) -> XnbValue {
        GameCatalogTests.table(rows.map { ($0.0, XnbValue.object($0.1)) })
    }

    private static func catalog() -> GameCatalog {
        var tables = ItemFamilyTables()
        tables.shirts = typed([("1234", ["DisplayName": .string("Chemise"), "Texture": .null, "SpriteIndex": .int(17)])])
        tables.pants = typed([("3", ["DisplayName": .string("Pantalon"), "Texture": .null, "SpriteIndex": .int(1)])])
        tables.tools = typed([("Broken", ["DisplayName": .string("Sans index"), "Texture": .null, "MenuSpriteIndex": .int(-1)])])
        let objects = GameCatalogTests.table([
            ("517", GameCatalogTests.object("Glow Ring", "Anneau lumineux", category: -96, sprite: 3)),
            ("128", GameCatalogTests.object("Pufferfish", "Poisson-globe", category: -4, sprite: 2)),
            ("SmokedFish", GameCatalogTests.object("Smoked Fish", "Poisson fumé", category: -26, sprite: 5)),
        ])
        return GameCatalog.build(objects: objects, bigCraftables: GameCatalogTests.table([]),
                                 language: "fr", tables: tables) { _ in nil }
    }

    private static func item(_ family: ItemFamily, _ id: String, color: ItemTint? = nil) -> InventoryItem {
        var item = InventoryItem(slotIndex: 0, itemId: id, name: "internal", stack: 1, isObject: false)
        item.family = family
        item.color = color
        return item
    }

    @Test func aShirtDrawsItsMaskTintedByTheClothesColor() {
        let sheets = ItemIconSheets(sheets: ["Characters/Farmer/shirts": ItemIconSheetsTests.sheet(width: 256, height: 320)])
        let red = ItemTint(r: 255, g: 0, b: 0, a: 255)
        guard let icon = sheets.icon(for: Self.item(.shirt, "1234", color: red), in: Self.catalog()) else {
            Issue.record("icône de chemise manquante")
            return
        }
        // Chemise 17 : base (8, 32), masque opaque (136, 32) posé dessus, teint en rouge.
        #expect(icon.rgba[0] == 136)
        #expect(icon.rgba[1] == 0)
        #expect(icon.key == "Characters/Farmer/shirts#17#8x8#255.0.0.255")
        #expect(ItemIconSheets.iconKey(for: Self.item(.shirt, "1234", color: red), in: Self.catalog()) == icon.key)
        // Sans couleur lue, le masque se pose quand même, non teint.
        let plain = sheets.icon(for: Self.item(.shirt, "1234"), in: Self.catalog())
        #expect(plain?.rgba[0] == 136)
        #expect(plain?.rgba[1] == 32)
    }

    @Test func pantsTintTheirBase() {
        let sheets = ItemIconSheets(sheets: ["Characters/Farmer/pants": ItemIconSheetsTests.sheet(width: 576, height: 2800)])
        let green = ItemTint(r: 0, g: 255, b: 0, a: 255)
        let icon = sheets.icon(for: Self.item(.pants, "3", color: green), in: Self.catalog())
        // Pantalon 1 : (192, 672) ; 672 tronqué à l'octet = 160.
        #expect(icon?.rgba[0] == 0)
        #expect(icon?.rgba[1] == 160)
        #expect(ItemIconSheets.iconKey(for: Self.item(.pants, "3", color: green), in: Self.catalog()) == icon?.key)
    }

    @Test func aRingIsDrawnFromTheObjectsTable() {
        let sheets = ItemIconSheets(sheets: ["Maps/springobjects": ItemIconSheetsTests.sheet(width: 32, height: 32)])
        let ring = Self.item(.objectSprite, "517")
        #expect(Self.catalog().entry(for: ring)?.displayName == "Anneau lumineux")
        let icon = sheets.icon(for: ring, in: Self.catalog())
        // Case 3 d'une planche de 2 colonnes : (16, 16).
        #expect(icon?.rgba[0] == 16)
        #expect(icon?.rgba[1] == 16)
        #expect(ItemIconSheets.iconKey(for: ring, in: Self.catalog()) == icon?.key)
    }

    @Test func smokedFishShowsItsFishUnderASmokeVeil() {
        let sheets = ItemIconSheets(sheets: ["Maps/springobjects": ItemIconSheetsTests.sheet(width: 32, height: 64)])
        var smoked = InventoryItem(slotIndex: 0, itemId: "(O)SmokedFish", name: "Smoked Fish", stack: 1, isObject: true)
        smoked.preservedId = "128"
        guard let icon = sheets.icon(for: smoked, in: Self.catalog()) else {
            Issue.record("poisson fumé sans icône")
            return
        }
        // Poisson 2 : (0, 16, 0, 255). Voile (80, 30, 10, 153) posé dessus : le vert assombri à 16 × 102 / 255 = 6.
        #expect(icon.rgba[0] == 0)
        #expect(icon.rgba[1] == 6)
        #expect(icon.rgba[3] == 255)
        #expect(icon.key == "Maps/springobjects#2#16#fume")
        #expect(ItemIconSheets.iconKey(for: smoked, in: Self.catalog()) == icon.key)
        // Sans poisson lu : aucune icône plutôt que celle du produit générique.
        smoked.preservedId = nil
        #expect(sheets.icon(for: smoked, in: Self.catalog()) == nil)
        #expect(ItemIconSheets.iconKey(for: smoked, in: Self.catalog()) == nil)
    }

    @Test func aToolWithoutAnyIndexHasNoEntry() {
        #expect(Self.catalog().entry(for: Self.item(.tool, "Broken")) == nil)
    }
}
