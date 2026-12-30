import Foundation
import Testing
@testable import StarHubTHCore

/// **B6 partie E — qualité des objets.** `<quality>` vaut 0 (normale), 1 (argent),
/// 2 (or) ou 4 (iridium) ; absent = 0. Une valeur lue inconnue ne s'écrase pas,
/// un gros objet n'est jamais réécrit, et un `<quality>` absent ne s'ajoute que si
/// l'utilisateur change la qualité.
@Suite struct SaveItemQualityTests {
    private func nodes(_ items: String) throws -> [XMLElement] {
        let xml = "<items xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\">\(items)</items>"
        let root = try XMLElement(xmlString: xml)
        return root.elements(forName: "Item")
    }

    private func object(quality: String?, bigCraftable: Bool = false) -> String {
        let q = quality.map { "<quality>\($0)</quality>" } ?? ""
        let big = bigCraftable ? "<bigCraftable>true</bigCraftable>" : ""
        return "<Item xsi:type=\"Object\"><name>Parsnip</name><itemId>24</itemId><stack>3</stack>\(big)\(q)</Item>"
    }

    private func qualities(_ node: XMLElement) -> [String] {
        node.elements(forName: "quality").compactMap(\.stringValue)
    }

    @Test func readsQuality() throws {
        #expect(SaveDocument.slots(try nodes(object(quality: "4")))[0].quality == 4)
        #expect(SaveDocument.slots(try nodes(object(quality: nil)))[0].quality == 0)
    }

    @Test func writesChangedQuality() throws {
        for start in [nil, "0"] as [String?] {
            let items = try nodes(object(quality: start))
            var item = SaveDocument.slots(items)[0]
            item.quality = ItemQuality.gold.rawValue
            SaveDocument.apply([item], to: items)
            #expect(qualities(items[0]) == ["2"])
        }
    }

    @Test func missingQualityStaysAbsentWhenUnchanged() throws {
        let items = try nodes(object(quality: nil))
        var item = SaveDocument.slots(items)[0]
        item.stack = 9
        SaveDocument.apply([item], to: items)
        #expect(qualities(items[0]).isEmpty)
    }

    @Test func unknownQualityRoundTrips() throws {
        let items = try nodes(object(quality: "3"))
        let item = SaveDocument.slots(items)[0]
        #expect(item.quality == 3)
        #expect(ItemQuality(rawValue: 3) == nil)
        SaveDocument.apply([item], to: items)
        #expect(qualities(items[0]) == ["3"])
    }

    @Test func bigCraftableQualityUntouched() throws {
        let items = try nodes(object(quality: "0", bigCraftable: true))
        var item = SaveDocument.slots(items)[0]
        #expect(!item.qualityEditable)
        item.quality = ItemQuality.iridium.rawValue
        SaveDocument.apply([item], to: items)
        #expect(qualities(items[0]) == ["0"])
    }

    @Test func qualityOnlyChangeIsAnEdit() throws {
        let read = SaveDocument.slots(try nodes(object(quality: "0")))
        var edited = read
        edited[0].quality = ItemQuality.silver.rawValue
        #expect(SlotEdit.changes(edited, from: read).count == 1)
    }

    @Test func holdsSameItemIgnoresQuality() throws {
        let read = SaveDocument.slots(try nodes(object(quality: "0")))[0]
        var edited = read
        edited.quality = ItemQuality.iridium.rawValue
        #expect(edited.holdsSameItem(as: read))
    }
}
