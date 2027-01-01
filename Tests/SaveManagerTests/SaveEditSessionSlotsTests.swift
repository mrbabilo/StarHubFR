import Foundation
import Testing
@testable import StarHubTHCore

/// **B6 plan 2, tâche 5.** Poser un objet neuf, trier le sac et un coffre depuis la session ;
/// l'écriture d'un tri déplace les nœuds entiers (`modData` compris), sans rien fusionner.
@Suite @MainActor struct SaveEditSessionSlotsTests {
    private static let strawberry = GameCatalog.Entry(id: "400", displayName: "Fraise", texture: nil, spriteIndex: 400,
                                                      category: -79,
                                                      creation: .init(name: "Strawberry", type: "Basic", price: 120, edibility: 20))
    private static let newStrawberry = NewItem(entry: strawberry, isBigCraftable: false, stack: 4, quality: 0)

    private static func item(_ slot: Int, _ id: String, _ name: String, stack: Int) -> InventoryItem {
        InventoryItem(slotIndex: slot, itemId: id, name: name, stack: stack, isObject: true)
    }

    private static func chest(_ items: [InventoryItem], editable: Bool = true) -> SaveChest {
        SaveChest(id: "Farm@1,1", location: "Farm", tileX: 1, tileY: 1, name: "Chest", kind: .placed,
                  items: items, isEditable: editable)
    }

    private func session(bag: [InventoryItem], chests: [SaveChest] = []) -> SaveEditSession {
        let info = makeTestSave(folderName: "B6S_\(UUID().uuidString)", fileURL: URL(fileURLWithPath: "/tmp/b6s"))
        let session = SaveEditSession(save: info, notes: SaveNotesStore())
        session.load(SaveContents(inventory: bag, chests: chests, stamp: SaveDocument.Stamp(of: Data("x".utf8))))
        return session
    }

    private func catalog() -> GameCatalog {
        GameCatalog.build(objects: .dictionary([
            XnbPair(key: .string("24"), value: .object(["Name": .string("Parsnip"), "DisplayName": .string("Panais"),
                                                         "Category": .int(-75), "Type": .string("Basic"), "Price": .int(35)])),
            XnbPair(key: .string("130"), value: .object(["Name": .string("Tuna"), "DisplayName": .string("Thon"),
                                                          "Category": .int(-4), "Type": .string("Fish"), "Price": .int(100)])),
        ]), bigCraftables: .dictionary([]), language: "fr") { _ in nil }
    }

    @Test func placeFillsAnEmptySlotOnly() {
        let session = session(bag: [Self.item(0, "24", "Parsnip", stack: 3), InventoryItem.empty(slot: 1)])
        #expect(session.place(Self.newStrawberry, inBagSlot: 1))
        #expect(session.inventory[1].isObject && session.inventory[1].itemId == "400" && session.inventory[1].stack == 4)
        #expect(session.changeCount == 1)
        // Case occupée, rang hors du sac : rien ne change.
        #expect(!session.place(Self.newStrawberry, inBagSlot: 0))
        #expect(!session.place(Self.newStrawberry, inBagSlot: 9))
        #expect(session.inventory[0].itemId == "24")
        #expect(session.changeCount == 1)
    }

    @Test func chestPlacementAndFreeSlots() {
        let session = session(bag: [], chests: [Self.chest([InventoryItem.empty(slot: 0), Self.item(1, "24", "Parsnip", stack: 1)])])
        #expect(session.freeSlotCount(inChest: "Farm@1,1") == 1)
        #expect(session.place(Self.newStrawberry, inChest: "Farm@1,1", slot: 0))
        #expect(session.freeSlotCount(inChest: "Farm@1,1") == 0)
        #expect(!session.place(Self.newStrawberry, inChest: "Nowhere", slot: 0))
    }

    @Test func readOnlyChestIsNeverChanged() {
        let session = session(bag: [], chests: [Self.chest([InventoryItem.empty(slot: 0)], editable: false)])
        #expect(session.freeSlotCount(inChest: "Farm@1,1") == 0)
        #expect(!session.place(Self.newStrawberry, inChest: "Farm@1,1", slot: 0))
        session.sortChest("Farm@1,1")
        #expect(session.changeCount == 0)
    }

    @Test func sortingASortedBagChangesNothing() async {
        let session = session(bag: [Self.item(0, "130", "Tuna", stack: 1), Self.item(1, "24", "Parsnip", stack: 3),
                                    InventoryItem.empty(slot: 2)])
        await session.loadCatalog({ [catalog = catalog()] in .success(catalog) },
                                  icons: { _ in ItemIconSheets(sheets: [:]) }, mods: { ContentPatcherObjects() })
        session.sortBag()
        #expect(session.changeCount == 0)
        #expect(session.pendingEdits().items == nil)
    }

    @Test func sortingAChestEditsOnlyMovedSlots() async {
        let session = session(bag: [], chests: [Self.chest([Self.item(0, "24", "Parsnip", stack: 3), InventoryItem.empty(slot: 1),
                                                            Self.item(2, "130", "Tuna", stack: 1)])])
        await session.loadCatalog({ [catalog = catalog()] in .success(catalog) },
                                  icons: { _ in ItemIconSheets(sheets: [:]) }, mods: { ContentPatcherObjects() })
        session.sortChest("Farm@1,1")
        #expect(session.chests[0].items.map(\.itemId) == ["130", "24", ""])
        let edits = session.pendingEdits().chests?["Farm@1,1"] ?? []
        #expect(edits.count == 3)
        #expect(session.chests[0].items.map(\.stack) == [1, 3, 0])
    }

    @Test func pickableEntriesKeepCreatableObjectsSortedByName() async {
        let session = session(bag: [])
        #expect(session.pickableEntries.isEmpty)
        await session.loadCatalog({ [catalog = catalog()] in .success(catalog) },
                                  icons: { _ in ItemIconSheets(sheets: [:]) }, mods: { ContentPatcherObjects() })
        #expect(session.pickableEntries.map(\.entry.displayName) == ["Panais", "Thon"])
        #expect(session.pickableEntries.allSatisfy { !$0.isMod })
        #expect(session.pickableEntries.first?.category == .crops)
    }
}

/// L'écriture d'un tri : nœuds entiers permutés, longueur gardée, objet neuf posé puis trié.
@Suite struct SaveSortWriteTests {
    private static func object(_ name: String, _ id: String, _ stack: Int, mod: String = "") -> String {
        let data = mod.isEmpty ? "" : "<modData><item><key><string>k</string></key><value><string>\(mod)</string></value></item></modData>"
        return "<Item xsi:type=\"Object\"><name>\(name)</name><itemId>\(id)</itemId><stack>\(stack)</stack>\(data)</Item>"
    }
    private static let empty = "<Item xsi:nil=\"true\" />"

    private func document(_ items: String, _ env: TestEnvironment) throws -> SaveDocument {
        let xml = """
            <?xml version="1.0" encoding="utf-8"?><SaveGame xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\
            <player><name>J</name><items>\(items)</items></player><locations /></SaveGame>
            """
        return try SaveDocument(contentsOf: env.makeSave(named: "S_\(UUID().uuidString)", content: xml).fileURL)
    }

    @Test func aPermutationMovesWholeNodes() throws {
        let env = TestEnvironment()
        defer { env.cleanup() }
        let save = try document(Self.object("Parsnip", "24", 3, mod: "gardé") + Self.empty + Self.object("Tuna", "130", 1), env)
        let read = try #require(save.inventory())
        // Thon, Panais, vide : un cycle de trois cases.
        var sorted = [read[2], read[0], read[1]]
        for index in sorted.indices { sorted[index].slotIndex = index }
        try save.applySlots(bag: SlotEdit.changes(sorted, from: read), chests: nil)

        let after = try #require(save.inventory())
        #expect(after.map(\.itemId) == ["130", "24", ""])
        #expect(after.map(\.stack) == [1, 3, 0])
        // Le nœud du panais est arrivé entier, `modData` compris.
        let text = String(decoding: save.serialized(), as: UTF8.self)
        #expect(text.contains("<string>gardé</string>"))
        #expect(text.components(separatedBy: "<Item").count - 1 == 3)
    }

    /// Revue finale plan 2, Mineur 5 : un nœud déplacé n'est pas réécrit (pas de `<stack>` ajouté).
    @Test func aMovedNodeKeepsItsBytes() throws {
        let env = TestEnvironment()
        defer { env.cleanup() }
        let bare = "<Item xsi:type=\"Object\"><name>Tuna</name><itemId>130</itemId></Item>"
        let save = try document(Self.empty + bare, env)
        let read = try #require(save.inventory())
        var sorted = [read[1], read[0]]
        for index in sorted.indices { sorted[index].slotIndex = index }
        try save.applySlots(bag: SlotEdit.changes(sorted, from: read), chests: nil)
        let text = String(decoding: save.serialized(), as: UTF8.self)
        #expect(text.contains(bare))
        #expect(save.inventory()?.map(\.itemId) == ["130", ""])
    }

    @Test func aNewItemPlacedThenSortedIsWritten() throws {
        let env = TestEnvironment()
        defer { env.cleanup() }
        let save = try document(Self.object("Tuna", "130", 1) + Self.empty, env)
        let read = try #require(save.inventory())
        let entry = GameCatalog.Entry(id: "400", displayName: "Fraise", texture: nil, spriteIndex: 400, category: -79,
                                      creation: .init(name: "Strawberry", type: "Basic", price: 120, edibility: 20))
        var created = try #require(InventoryItem.new(slot: 0, from: NewItem(entry: entry, isBigCraftable: false, stack: 2, quality: 0)))
        // Posé en case 1 (vide) puis trié en tête : le thon part en case 1.
        var tuna = read[0]
        tuna.slotIndex = 1
        created.slotIndex = 0
        try save.applySlots(bag: SlotEdit.changes([created, tuna], from: read), chests: nil)
        #expect(save.inventory()?.map(\.itemId) == ["400", "130"])
    }
}
