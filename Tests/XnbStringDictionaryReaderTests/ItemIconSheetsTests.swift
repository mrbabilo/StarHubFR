import CoreGraphics
import Foundation
import Testing
@testable import StarHubTHCore

/// Les planches d'icônes et la découpe par case (B6-C2) : planches fabriquées
/// dont chaque pixel vaut sa position — aucune donnée du jeu dans le dépôt ;
/// le jeu réel seulement derrière `STARDEW_CONTENT_DIR`.
struct ItemIconSheetsTests {
    /// Une planche fabriquée dont chaque pixel encode sa position : canal R = x,
    /// canal G = y — la découpe se prouve par les deux premiers octets de l'icône.
    static func sheet(width: Int, height: Int) -> XnbTexture {
        var rgba = [UInt8]()
        rgba.reserveCapacity(width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                rgba.append(UInt8(truncatingIfNeeded: x))
                rgba.append(UInt8(truncatingIfNeeded: y))
                rgba.append(0)
                rgba.append(255)
            }
        }
        return XnbTexture(width: width, height: height, rgba: rgba)
    }

    @Test func theSheetOfAnEntry() {
        let objects = GameCatalogTests.table([
            ("24", GameCatalogTests.object("Parsnip", "Panais", sprite: 24)),
            ("M", GameCatalogTests.object("Thing", "Chose", texture: .string("TileSheets\\Objects_2"))),
        ])
        let bigs = GameCatalogTests.table([
            ("130", .object(["Name": .string("Chest"), "DisplayName": .string("Coffre"),
                             "Texture": .null, "SpriteIndex": .int(130)])),
        ])
        let catalog = GameCatalog.build(objects: objects, bigCraftables: bigs, language: "fr") { _ in nil }
        guard let parsnip = catalog.entry(for: GameCatalogTests.item("24")),
              let chest = catalog.entry(for: GameCatalogTests.item("130", bigCraftable: true)),
              let mod = catalog.entry(for: GameCatalogTests.item("M")) else {
            Issue.record("entrées du catalogue manquantes")
            return
        }
        // `Texture` vide : la planche par défaut de la table.
        #expect(ItemIconSheets.sheetName(for: parsnip, bigCraftable: false) == "Maps/springobjects")
        #expect(ItemIconSheets.sheetName(for: chest, bigCraftable: true) == "TileSheets/Craftables")
        // Le séparateur du jeu est `\` : converti en `/` pour le chemin.
        #expect(ItemIconSheets.sheetName(for: mod, bigCraftable: false) == "TileSheets/Objects_2")
    }

    @Test func sourceRectFollowsTheGameGrid() {
        // 32 de large : deux colonnes ; une case d'objet (16) par rangée.
        #expect(ItemIconSheets.sourceRect(index: 3, sheetWidth: 32, sheetHeight: 32, tileHeight: 16)?.x == 16)
        #expect(ItemIconSheets.sourceRect(index: 3, sheetWidth: 32, sheetHeight: 32, tileHeight: 16)?.y == 16)
        // index 4 : rangée 2, y 32 + 16 > 32 — hors de la planche.
        #expect(ItemIconSheets.sourceRect(index: 4, sheetWidth: 32, sheetHeight: 32, tileHeight: 16) == nil)
        #expect(ItemIconSheets.sourceRect(index: -1, sheetWidth: 32, sheetHeight: 32, tileHeight: 16) == nil)
        // Gros objet : une case fait 32 de haut — index 1 → (16, 0).
        #expect(ItemIconSheets.sourceRect(index: 1, sheetWidth: 32, sheetHeight: 32, tileHeight: 32)?.x == 16)
        #expect(ItemIconSheets.sourceRect(index: 1, sheetWidth: 32, sheetHeight: 32, tileHeight: 32)?.y == 0)
    }

    @Test func anIconIsCutFromItsSheet() {
        let objects = GameCatalogTests.table([("1", GameCatalogTests.object("Berry", "Baie", sprite: 1))])
        let catalog = GameCatalog.build(objects: objects, bigCraftables: GameCatalogTests.table([]),
                                        language: "fr") { _ in nil }
        let sheet = Self.sheet(width: 32, height: 32)
        let sheets = ItemIconSheets(sheets: ["Maps/springobjects": sheet])
        guard let icon = sheets.icon(for: GameCatalogTests.item("1"), in: catalog) else {
            Issue.record("icône manquante")
            return
        }
        #expect(icon.width == 16)
        #expect(icon.height == 16)
        #expect(icon.key == "Maps/springobjects#1#16")
        // Premier pixel = celui de (16, 0) de la planche : R = 16, G = 0.
        let offset = (0 * 32 + 16) * 4
        #expect(icon.rgba[0] == sheet.rgba[offset])
        #expect(icon.rgba[1] == sheet.rgba[offset + 1])
        // Dernier pixel = celui de (31, 15) : la case est bien 16 de large.
        let last = 16 * 16 * 4 - 4
        #expect(icon.rgba[last] == 31)
        #expect(icon.rgba[last + 1] == 15)
    }

    /// Une planche 32×16 : case 0 blanche opaque, case 1 blanche à moitié transparente.
    private static func tintSheets() -> (ItemIconSheets, GameCatalog) {
        var rgba = [UInt8](repeating: 255, count: 32 * 16 * 4)
        for y in 0..<16 {
            for x in 16..<32 {
                let o = (y * 32 + x) * 4
                (rgba[o], rgba[o + 1], rgba[o + 2], rgba[o + 3]) = (128, 128, 128, 128)
            }
        }
        let objects = GameCatalogTests.table([("0", GameCatalogTests.object("Jam", "Confiture", sprite: 0))])
        let catalog = GameCatalog.build(objects: objects, bigCraftables: GameCatalogTests.table([]),
                                        language: "fr") { _ in nil }
        let sheet = XnbTexture(width: 32, height: 16, rgba: rgba)
        return (ItemIconSheets(sheets: ["Maps/springobjects": sheet]), catalog)
    }

    @Test func tintLayerUsesNextCell() {
        let (sheets, catalog) = Self.tintSheets()
        var item = GameCatalogTests.item("0")
        item.color = ItemTint(r: 255, g: 0, b: 0, a: 255)
        guard let icon = sheets.icon(for: item, in: catalog) else { Issue.record("icône manquante"); return }
        // Base blanche opaque, calque (case 1) rouge à moitié transparent par-dessus :
        // 128 de rouge prémultiplié + base 255 × (255-128)/255 = 127 → R 255, G 127, B 127.
        #expect(Array(icon.rgba[0..<4]) == [255, 127, 127, 255])
        #expect(icon.key.hasPrefix("Maps/springobjects#0#16#"))
        #expect(icon.key != sheets.icon(for: GameCatalogTests.item("0"), in: catalog)?.key)
        #expect(ItemIconSheets.iconKey(for: item, in: catalog) == icon.key)
    }

    @Test func tintBaseWhenSameIndex() {
        let (sheets, catalog) = Self.tintSheets()
        var item = GameCatalogTests.item("0")
        item.color = ItemTint(r: 255, g: 0, b: 0, a: 255)
        item.tintsBase = true
        guard let icon = sheets.icon(for: item, in: catalog) else { Issue.record("icône manquante"); return }
        #expect(Array(icon.rgba[0..<4]) == [255, 0, 0, 255])
    }

    @Test func noColorGivesTheBaseIcon() {
        let (sheets, catalog) = Self.tintSheets()
        let plain = sheets.icon(for: GameCatalogTests.item("0"), in: catalog)
        #expect(Array(plain?.rgba[0..<4] ?? []) == [255, 255, 255, 255])
        #expect(plain?.key == "Maps/springobjects#0#16")
    }

    @Test func aBigCraftableTakesTwoTilesFromCraftables() {
        let catalog = GameCatalogTests.catalog()
        // Planches assez grandes pour la case 130 des deux tables.
        let sheets = ItemIconSheets(sheets: [
            "Maps/springobjects": Self.sheet(width: 32, height: 1056),   // 130 → rangée 65, y 1040
            "TileSheets/Craftables": Self.sheet(width: 32, height: 2112), // 130 → rangée 65, y 2080
        ])
        let tuna = sheets.icon(for: GameCatalogTests.item("130"), in: catalog)
        let chest = sheets.icon(for: GameCatalogTests.item("130", bigCraftable: true), in: catalog)
        // Le même numéro `130` : deux planches différentes, une case de 32 pour le gros objet.
        #expect(tuna?.key == "Maps/springobjects#130#16")
        #expect(chest?.key == "TileSheets/Craftables#130#32")
        #expect(tuna?.width == 16)
        #expect(tuna?.height == 16)
        #expect(chest?.width == 16)
        #expect(chest?.height == 32)
    }

    @Test func aMissingSheetGivesNoIcon() {
        // « Mods/Thing » absent du dictionnaire : pas d'icône, pas d'erreur.
        let sheets = ItemIconSheets(sheets: [:])
        #expect(sheets.icon(for: GameCatalogTests.item("Mod.Thing"), in: GameCatalogTests.catalog()) == nil)
    }

    /// B6-D3 — la planche d'un mod vient du PNG que son pack a chargé :
    /// `Content` ne l'a pas, `modTextures` la fournit.
    @Test func aModSheetComesFromItsPng() throws {
        let source = Self.sheet(width: 32, height: 16)
        let png = try PngTextureTests.writePng(source.rgba, width: source.width, height: source.height)
        defer { try? FileManager.default.removeItem(at: png.deletingLastPathComponent()) }
        var mods = ContentPatcherObjects()
        mods.objects["A"] = GameCatalog.Entry(id: "A", displayName: "Chose", texture: "Mods/A/Objects",
                                              spriteIndex: 1, category: -75)
        mods.textures[ContentPatcherObjects.assetKey("Mods/A/Objects")] = png
        let catalog = GameCatalog.build(objects: GameCatalogTests.table([]),
                                        bigCraftables: GameCatalogTests.table([]),
                                        language: "fr") { _ in nil }.merging(mods)
        // Dossier `Content` vide : la planche ne peut venir que du PNG.
        let content = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString).appendingPathComponent("Content")
        try FileManager.default.createDirectory(at: content, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: content.deletingLastPathComponent()) }
        let sheets = ItemIconSheets(gameContent: content, catalog: catalog, memory: ItemIconMemory())
        guard let icon = sheets.icon(for: GameCatalogTests.item("A"), in: catalog) else {
            Issue.record("icône du mod manquante")
            return
        }
        #expect(icon.width == 16)
        #expect(icon.height == 16)
        #expect(icon.key == "Mods/A/Objects#1#16")
        // Case 1 : colonne 16 de la planche 32×16 — premier pixel (16, 0).
        #expect(icon.rgba[0] == 16)
        #expect(icon.rgba[1] == 0)
        // Dernier pixel de la case : (31, 15) — la case est bien 16 de large.
        let last = 16 * 16 * 4 - 4
        #expect(icon.rgba[last] == 31)
        #expect(icon.rgba[last + 1] == 15)
    }

    /// B6-D3 — un mod qui `Load` un asset du jeu (retexture de
    /// `Maps/springobjects`) ne remplace pas la planche du jeu.
    @Test func aGameSheetIsNeverReplacedByAMod() throws {
        let pixels = [UInt8](repeating: 7, count: 32 * 32 * 4)
        let xnb = XnbTextureTests.makeTextureXnb(width: 32, height: 32, pixels: pixels)
        let content = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString).appendingPathComponent("Content")
        try FileManager.default.createDirectory(at: content.appendingPathComponent("Maps"),
                                                withIntermediateDirectories: true)
        try xnb.write(to: content.appendingPathComponent("Maps/springobjects.xnb"))
        defer { try? FileManager.default.removeItem(at: content.deletingLastPathComponent()) }
        // Le PNG du mod retexture la même clé : la planche du `.xnb` reste.
        let source = Self.sheet(width: 32, height: 32)
        let png = try PngTextureTests.writePng(source.rgba, width: source.width, height: source.height)
        var mods = ContentPatcherObjects()
        mods.textures[ContentPatcherObjects.assetKey("Maps/springobjects")] = png
        let catalog = GameCatalog.build(objects: GameCatalogTests.table([]),
                                        bigCraftables: GameCatalogTests.table([]),
                                        language: "fr") { _ in nil }.merging(mods)
        let sheets = ItemIconSheets(gameContent: content, catalog: catalog, memory: ItemIconMemory())
        // Pixels du `.xnb` (7 partout), pas ceux du PNG positionnel (0, 1, 2…).
        #expect(sheets.sheet(named: "Maps/springobjects")?.rgba == pixels)
    }

    @Test func anOutOfRangeIndexGivesNoIcon() {
        let objects = GameCatalogTests.table([("9", GameCatalogTests.object("Huge", "Énorme", sprite: 999))])
        let catalog = GameCatalog.build(objects: objects, bigCraftables: GameCatalogTests.table([]),
                                        language: "fr") { _ in nil }
        let sheets = ItemIconSheets(sheets: ["Maps/springobjects": Self.sheet(width: 32, height: 32)])
        // 999 → rangée 499, y 7984 : hors de la planche 32×32.
        #expect(sheets.icon(for: GameCatalogTests.item("9"), in: catalog) == nil)
    }

    /// Revue finale — une planche incohérente (octets ≠ largeur × hauteur × 4)
    /// n'est jamais découpée : pas d'icône, surtout pas de crash.
    @Test func anInconsistentSheetGivesNoIcon() {
        let objects = GameCatalogTests.table([("1", GameCatalogTests.object("Berry", "Baie", sprite: 1))])
        let catalog = GameCatalog.build(objects: objects, bigCraftables: GameCatalogTests.table([]),
                                        language: "fr") { _ in nil }
        let sheet = XnbTexture(width: 32, height: 32, rgba: [UInt8](repeating: 0, count: 10))
        let sheets = ItemIconSheets(sheets: ["Maps/springobjects": sheet])
        #expect(sheets.icon(for: GameCatalogTests.item("1"), in: catalog) == nil)
    }

    /// Revue finale — un objet et un gros objet d'un même mod partageant
    /// planche et `SpriteIndex` : la hauteur de case distingue leurs clés,
    /// ils ne partagent pas l'image du cache.
    @Test func anObjectAndABigCraftableOnTheSameSheetHaveDifferentKeys() {
        let objects = GameCatalogTests.table([
            ("M", GameCatalogTests.object("Thing", "Chose", texture: .string("Mods\\Thing"), sprite: 3)),
        ])
        let bigs = GameCatalogTests.table([
            ("N", .object(["Name": .string("Big Thing"), "DisplayName": .string("Grosse chose"),
                           "Texture": .string("Mods\\Thing"), "SpriteIndex": .int(3)])),
        ])
        let catalog = GameCatalog.build(objects: objects, bigCraftables: bigs, language: "fr") { _ in nil }
        let sheets = ItemIconSheets(sheets: ["Mods/Thing": Self.sheet(width: 32, height: 64)])
        let thing = sheets.icon(for: GameCatalogTests.item("M"), in: catalog)
        let bigThing = sheets.icon(for: GameCatalogTests.item("N", bigCraftable: true), in: catalog)
        #expect(thing?.key == "Mods/Thing#3#16")
        #expect(bigThing?.key == "Mods/Thing#3#32")
        // La clé se calcule sans découper ; sans entrée de catalogue, pas de clé.
        #expect(ItemIconSheets.iconKey(for: GameCatalogTests.item("M"), in: catalog) == "Mods/Thing#3#16")
        #expect(ItemIconSheets.iconKey(for: GameCatalogTests.item("N", bigCraftable: true), in: catalog) == "Mods/Thing#3#32")
        #expect(ItemIconSheets.iconKey(for: GameCatalogTests.item("unknown"), in: catalog) == nil)
    }

    @Test func cgImageKeepsTheSize() {
        let icon = ItemIcon(width: 16, height: 16, rgba: [UInt8](repeating: 0, count: 16 * 16 * 4), key: "test#0#16")
        let image = icon.cgImage()
        #expect(image?.width == 16)
        #expect(image?.height == 16)
    }

    @Test(.enabled(if: XnbGameDataTests.content != nil, "STARDEW_CONTENT_DIR absent — dossier Content du jeu"))
    func theInstalledGameHasAnIconForEveryVanillaItem() throws {
        guard let content = XnbGameDataTests.content else { return }
        let catalog = try GameCatalog.load(gameContent: content, language: "fr").get()
        let sheets = ItemIconSheets(gameContent: content, catalog: catalog, memory: ItemIconMemory())
        // Chaque entrée des deux tables a son icône — compté depuis le
        // catalogue, pas figé (mesuré 807 + 182 sur le jeu 1.6.15).
        let objects = catalog.objects.values.filter {
            sheets.icon(for: GameCatalogTests.item($0.id), in: catalog) != nil
        }
        let bigs = catalog.bigCraftables.values.filter {
            sheets.icon(for: GameCatalogTests.item($0.id, object: false, bigCraftable: true), in: catalog) != nil
        }
        #expect(objects.count == catalog.objects.count,
                "objets sans icône : \(catalog.objects.count - objects.count)")
        #expect(bigs.count == catalog.bigCraftables.count,
                "gros objets sans icône : \(catalog.bigCraftables.count - bigs.count)")
    }
}
