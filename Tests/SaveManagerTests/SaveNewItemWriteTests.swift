import Foundation
import Testing
@testable import StarHubTHCore

/// **B6 plan 2, tâche 3.** Un objet neuf posé dans une case vide du sac : le nœud `xsi:nil` est
/// remplacé à son rang, aucun nœud ajouté ni retiré, et la partie relue porte l'objet.
@Suite struct SaveNewItemWriteTests {
    private static let parsnip = "<Item xsi:type=\"Object\"><name>Parsnip</name><itemId>24</itemId><stack>3</stack></Item>"
    private static let empty = "<Item xsi:nil=\"true\" />"

    private static func xml(_ items: String) -> String {
        """
        <?xml version="1.0" encoding="utf-8"?><SaveGame xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">\
        <player><name>Jemila</name><items>\(items)</items></player><locations /></SaveGame>
        """
    }

    private static func strawberry(stack: Int = 5) -> NewItem {
        let entry = GameCatalog.Entry(id: "400", displayName: "Fraise", texture: nil, spriteIndex: 400, category: -79,
                                      creation: .init(name: "Strawberry", type: "Basic", price: 120, edibility: 20))
        return NewItem(entry: entry, isBigCraftable: false, stack: stack, quality: 2)
    }

    private func document(_ xml: String, _ env: TestEnvironment) throws -> SaveDocument {
        let info = try env.makeSave(named: "N_\(UUID().uuidString)", content: xml)
        return try SaveDocument(contentsOf: info.fileURL)
    }

    @Test func placesIntoAnEmptySlotWithoutChangingTheLength() throws {
        let env = TestEnvironment()
        defer { env.cleanup() }
        let save = try document(Self.xml(Self.empty + Self.parsnip + Self.empty), env)
        let read = try #require(save.inventory())
        var edited = read
        edited[0] = try #require(InventoryItem.new(slot: 0, from: Self.strawberry()))
        try save.applySlots(bag: SlotEdit.changes(edited, from: read), chests: nil)

        let after = try #require(save.inventory())
        #expect(after.count == 3)
        #expect(after[0].isObject && after[0].itemId == "400" && after[0].name == "Strawberry")
        #expect(after[0].stack == 5 && after[0].quality == 2)
        #expect(after[1].itemId == "24" && after[1].stack == 3)
        #expect(after[2].itemId.isEmpty && !after[2].isObject)

        // Aller-retour par le fichier : la partie relue lit l'objet neuf comme un `Object`.
        let reread = try document(String(decoding: save.serialized(), as: UTF8.self), env)
        let again = try #require(reread.inventory())
        #expect(again.count == 3)
        #expect(again[0].isObject && !again[0].isBigCraftable && again[0].itemId == "400" && again[0].stack == 5)
    }

    /// Revue finale plan 2, Important 1 et 2 : une case vidée puis garnie s'écrit (pas de faux
    /// `.changedOnDisk`), avec la quantité et la qualité éditées après la pose.
    @Test func clearedThenPlacedSlotIsWrittenWithEditedFields() throws {
        let env = TestEnvironment()
        defer { env.cleanup() }
        let save = try document(Self.xml(Self.parsnip + Self.empty), env)
        let read = try #require(save.inventory())
        var edited = read
        edited[0] = InventoryItem.empty(slot: 0)
        var placed = try #require(InventoryItem.new(slot: 0, from: Self.strawberry(stack: 5)))
        placed.stack = 50
        placed.quality = 4
        edited[0] = placed
        try save.applySlots(bag: SlotEdit.changes(edited, from: read), chests: nil)
        let after = try #require(save.inventory())
        #expect(after.map(\.itemId) == ["400", ""])
        #expect(after[0].stack == 50 && after[0].quality == 4)
    }

    @Test func refusesASlotFilledSinceReading() throws {
        let env = TestEnvironment()
        defer { env.cleanup() }
        let save = try document(Self.xml(Self.empty + Self.parsnip), env)
        let read = try #require(save.inventory())
        var edited = read
        edited[0] = try #require(InventoryItem.new(slot: 0, from: Self.strawberry()))
        // Lu vide, mais la case porte maintenant un objet : rien n'est posé.
        let filled = try document(Self.xml(Self.parsnip + Self.parsnip), env)
        #expect(throws: SaveDocument.Failure.changedOnDisk) {
            try filled.applySlots(bag: SlotEdit.changes(edited, from: read), chests: nil)
        }
        #expect(filled.inventory()?.map(\.itemId) == ["24", "24"])
    }
}
