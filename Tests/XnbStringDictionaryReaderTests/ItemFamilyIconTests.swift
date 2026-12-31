import Foundation
import Testing
@testable import StarHubTHCore

/// **B6 inventaire, plan 1 tâche 4 — les familles hors objets.** Armes, outils,
/// chapeaux, bottes, chemises, pantalons et meubles : planche par défaut,
/// découpe et taille de chaque famille, valeurs relevées sur le jeu 1.6
/// (colecrouter `Sprite.svelte.ts`, MIT, `eecd0c2`). Aucune donnée du jeu dans
/// le dépôt : planches et tables fabriquées.
struct ItemFamilyIconTests {
    private typealias Rect = ItemSpriteRules.Rect

    // MARK: - Règles de découpe

    @Test func hatRect() {
        #expect(ItemSpriteRules.sourceRect(family: .hat, index: 5, sheetWidth: 240, sheetHeight: 160, size: nil)
                == Rect(x: 100, y: 0, width: 20, height: 20))
        // Au bout d'une ligne de 240 px (12 chapeaux), la suivante commence 80 px plus bas.
        #expect(ItemSpriteRules.sourceRect(family: .hat, index: 12, sheetWidth: 240, sheetHeight: 160, size: nil)
                == Rect(x: 0, y: 80, width: 20, height: 20))
    }

    @Test func pantsRect() {
        #expect(ItemSpriteRules.sourceRect(family: .pants, index: 4, sheetWidth: 576, sheetHeight: 2800, size: nil)
                == Rect(x: 192, y: 1360, width: 16, height: 16))
        #expect(ItemSpriteRules.sourceRect(family: .pants, index: 0, sheetWidth: 576, sheetHeight: 2800, size: nil)
                == Rect(x: 0, y: 672, width: 16, height: 16))
    }

    @Test func shirtRectLeftHalf() {
        // Planche de 256 px : la moitié gauche (128 px) porte les bases, 16 chemises par rang de 32 px.
        #expect(ItemSpriteRules.sourceRect(family: .shirt, index: 17, sheetWidth: 256, sheetHeight: 320, size: nil)
                == Rect(x: 8, y: 32, width: 8, height: 8))
    }

    @Test func weaponToolAndBootsAreSixteenSquare() {
        for family in [ItemFamily.weapon, .tool, .boots] {
            #expect(ItemSpriteRules.sourceRect(family: family, index: 3, sheetWidth: 32, sheetHeight: 32, size: nil)
                    == Rect(x: 16, y: 16, width: 16, height: 16))
        }
    }

    @Test func furnitureExplicitSize() {
        let size = ItemSpriteRules.furnitureSize(type: "chair", tilesheetSize: "2 3")
        #expect(size == ItemSpriteRules.Size(width: 32, height: 48))
        // Les index comptent des cellules de 16 px, quelle que soit la taille dessinée.
        #expect(ItemSpriteRules.sourceRect(family: .furniture, index: 3, sheetWidth: 128, sheetHeight: 128, size: size)
                == Rect(x: 48, y: 0, width: 32, height: 48))
    }

    @Test func furnitureDefaultSizeByType() {
        #expect(ItemSpriteRules.furnitureSize(type: "long table", tilesheetSize: "-1 -1") == .init(width: 80, height: 48))
        #expect(ItemSpriteRules.furnitureSize(type: "Couch", tilesheetSize: nil) == .init(width: 48, height: 32))
        #expect(ItemSpriteRules.furnitureSize(type: "fireplace", tilesheetSize: "") == .init(width: 32, height: 80))
        #expect(ItemSpriteRules.furnitureSize(type: "inconnu", tilesheetSize: nil) == .init(width: 16, height: 32))
    }

    @Test func outOfSheetIsNil() {
        #expect(ItemSpriteRules.sourceRect(family: .weapon, index: 999, sheetWidth: 32, sheetHeight: 32, size: nil) == nil)
        #expect(ItemSpriteRules.sourceRect(family: .weapon, index: -1, sheetWidth: 32, sheetHeight: 32, size: nil) == nil)
        #expect(ItemSpriteRules.sourceRect(family: .hat, index: 0, sheetWidth: 10, sheetHeight: 80, size: nil) == nil)
        #expect(ItemSpriteRules.sourceRect(family: .pants, index: 0, sheetWidth: 100, sheetHeight: 2800, size: nil) == nil)
    }

    @Test func familiesHaveTheirDefaultSheet() {
        #expect(ItemSpriteRules.defaultSheet(.weapon) == "TileSheets/weapons")
        #expect(ItemSpriteRules.defaultSheet(.tool) == "TileSheets/tools")
        #expect(ItemSpriteRules.defaultSheet(.hat) == "Characters/Farmer/hats")
        #expect(ItemSpriteRules.defaultSheet(.boots) == "Maps/springobjects")
        #expect(ItemSpriteRules.defaultSheet(.shirt) == "Characters/Farmer/shirts")
        #expect(ItemSpriteRules.defaultSheet(.pants) == "Characters/Farmer/pants")
        #expect(ItemSpriteRules.defaultSheet(.furniture) == "TileSheets/furniture")
    }

    // MARK: - Tables du catalogue

    private static func typed(_ rows: [(String, [String: XnbValue])]) -> XnbValue {
        GameCatalogTests.table(rows.map { ($0.0, XnbValue.object($0.1)) })
    }

    private static func catalog() -> GameCatalog {
        var tables = ItemFamilyTables()
        tables.tools = typed([
            ("GoldAxe", ["DisplayName": .string("Hache d'or"), "Texture": .string("TileSheets\\tools"),
                         "SpriteIndex": .int(231), "MenuSpriteIndex": .int(257)]),
            ("Hoe", ["DisplayName": .string("Houe"), "Texture": .null, "SpriteIndex": .int(21), "MenuSpriteIndex": .int(-1)]),
        ])
        tables.weapons = typed([("47", ["DisplayName": .string("Faux"), "Texture": .null, "SpriteIndex": .int(47)])])
        tables.shirts = typed([("1234", ["DisplayName": .string("Chemise"), "Texture": .null, "SpriteIndex": .int(234)])])
        tables.pants = typed([("3", ["DisplayName": .string("Pantalon"), "Texture": .string("Mods/Pants"), "SpriteIndex": .int(1)])])
        tables.hats = [
            "5": "Cowboy/desc/true/false//Chapeau de cow-boy/",
            "7": "Chef/desc/true/false//Toque/9/Mods\\Hats",
            "Mod.Hat": "Mod/desc/true/false//Chapeau de mod/",
        ]
        tables.boots = [
            "504": "Sturdy/desc/50/1/0/0/Bottes solides//",
            "800": "Neuves/desc/50/1/0/0/Bottes neuves//12/Mods\\Boots",
        ]
        tables.furniture = [
            "1": "Chair/chair/-1 -1/1 1/4/100/-1/Chaise/",
            "2": "Table/table/3 2/3 2/1/100/-1/Grande table/40/Mods\\Furniture",
        ]
        return GameCatalog.build(objects: GameCatalogTests.table([]), bigCraftables: GameCatalogTests.table([]),
                                 language: "fr", tables: tables) { _ in nil }
    }

    private static func item(_ family: ItemFamily, _ id: String) -> InventoryItem {
        var item = InventoryItem(slotIndex: 0, itemId: id, name: "internal", stack: 1, isObject: false)
        item.family = family
        return item
    }

    @Test func toolUsesMenuSpriteIndex() {
        let catalog = Self.catalog()
        #expect(catalog.entry(for: Self.item(.tool, "GoldAxe"))?.spriteIndex == 257)
        #expect(catalog.entry(for: Self.item(.tool, "Hoe"))?.spriteIndex == 21)
        #expect(catalog.entry(for: Self.item(.tool, "GoldAxe"))?.displayName == "Hache d'or")
        #expect(catalog.entry(for: Self.item(.tool, "GoldAxe"))?.texture == "TileSheets\\tools")
    }

    @Test func familyEntriesComeFromTheirOwnTable() {
        let catalog = Self.catalog()
        #expect(catalog.entry(for: Self.item(.weapon, "47"))?.spriteIndex == 47)
        // Même identifiant dans une autre famille : pas confondu.
        #expect(catalog.entry(for: Self.item(.tool, "47")) == nil)
        #expect(catalog.entry(for: Self.item(.shirt, "1234"))?.displayName == "Chemise")
        #expect(catalog.entry(for: Self.item(.pants, "(P)3"))?.texture == "Mods/Pants")
        #expect(catalog.entry(for: Self.item(.weapon, "inconnu")) == nil)
    }

    @Test func hatBootsAndFurnitureStringRecords() {
        let catalog = Self.catalog()
        // Sans index écrit, l'index est l'identifiant ; le nom affiché est le champ 5, 6 ou 7.
        #expect(catalog.entry(for: Self.item(.hat, "5"))?.spriteIndex == 5)
        #expect(catalog.entry(for: Self.item(.hat, "5"))?.displayName == "Chapeau de cow-boy")
        #expect(catalog.entry(for: Self.item(.hat, "7"))?.spriteIndex == 9)
        #expect(catalog.entry(for: Self.item(.hat, "7"))?.texture == "Mods\\Hats")
        // Identifiant non numérique sans index : pas d'entrée, donc pas d'icône fausse.
        #expect(catalog.entry(for: Self.item(.hat, "Mod.Hat")) == nil)
        #expect(catalog.entry(for: Self.item(.boots, "504"))?.spriteIndex == 504)
        #expect(catalog.entry(for: Self.item(.boots, "800"))?.spriteIndex == 12)
        #expect(catalog.entry(for: Self.item(.furniture, "1"))?.size == .init(width: 16, height: 32))
        #expect(catalog.entry(for: Self.item(.furniture, "2"))?.size == .init(width: 48, height: 32))
        #expect(catalog.entry(for: Self.item(.furniture, "2"))?.spriteIndex == 40)
    }

    @Test func mergingKeepsTheFamilyEntries() {
        let merged = Self.catalog().merging(ContentPatcherObjects())
        #expect(merged.entry(for: Self.item(.weapon, "47"))?.spriteIndex == 47)
    }

    // MARK: - Icônes

    @Test func aHatIconIsCutFromTheHatSheet() {
        let catalog = Self.catalog()
        let sheet = ItemIconSheetsTests.sheet(width: 240, height: 80)
        let sheets = ItemIconSheets(sheets: ["Characters/Farmer/hats": sheet])
        guard let icon = sheets.icon(for: Self.item(.hat, "5"), in: catalog) else {
            Issue.record("icône de chapeau manquante")
            return
        }
        #expect(icon.width == 20)
        #expect(icon.height == 20)
        #expect(icon.key == "Characters/Farmer/hats#5#20x20")
        // Chapeau 5 : (100, 0) dans la planche.
        #expect(icon.rgba[0] == 100)
        #expect(icon.rgba[1] == 0)
        #expect(ItemIconSheets.iconKey(for: Self.item(.hat, "5"), in: catalog) == icon.key)
    }

    @Test func aToolIconUsesItsOwnTextureAndMenuIndex() {
        let sheet = ItemIconSheetsTests.sheet(width: 32, height: 32)
        // La table nomme `TileSheets\tools` : le séparateur du jeu devient `/`, l'index 257 sort de cette petite planche.
        let sheets = ItemIconSheets(sheets: ["TileSheets/tools": sheet])
        #expect(sheets.icon(for: Self.item(.tool, "GoldAxe"), in: Self.catalog()) == nil)
        let hoe = sheets.icon(for: Self.item(.tool, "Hoe"), in: Self.catalog())
        #expect(hoe == nil, "index 21 hors d'une planche 32×32")
    }

    @Test func aFurnitureIconTakesItsDrawnSize() {
        let sheet = ItemIconSheetsTests.sheet(width: 128, height: 128)
        let sheets = ItemIconSheets(sheets: ["Mods/Furniture": sheet])
        guard let icon = sheets.icon(for: Self.item(.furniture, "2"), in: Self.catalog()) else {
            Issue.record("icône de meuble manquante")
            return
        }
        #expect(icon.width == 48)
        #expect(icon.height == 32)
        // Index 40 : cellule de 16 px, (40 × 16) % 128 = 0, rang (40 × 16) / 128 = 5 → y = 5 × 16 = 80.
        #expect(icon.rgba[0] == 0)
        #expect(icon.rgba[1] == 80)
    }

    @Test func aFamilyWithoutTableHasNoIcon() {
        let sheets = ItemIconSheets(sheets: ["TileSheets/weapons": ItemIconSheetsTests.sheet(width: 32, height: 32)])
        #expect(sheets.icon(for: Self.item(.weapon, "99"), in: Self.catalog()) == nil)
    }
}
