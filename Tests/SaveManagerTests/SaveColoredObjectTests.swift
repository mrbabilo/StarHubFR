import Foundation
import Testing
@testable import StarHubTHCore

/// **B6 inventaire, plan 1 tâche 3 — `ColoredObject`.** Confitures, vins, fleurs
/// séchées : un objet comme un autre pour la quantité et la qualité, avec une
/// couleur lue pour teinter son icône. Rien d'autre n'est réécrit.
@Suite struct SaveColoredObjectTests {
    private func nodes(_ items: String) throws -> [XMLElement] {
        let xml = "<items xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\">\(items)</items>"
        return try XMLElement(xmlString: xml).elements(forName: "Item")
    }

    private static let color = "<color><B>0</B><G>143</G><R>10</R><A>255</A><PackedValue>4278226698</PackedValue></color>"

    private func colored(color: String? = SaveColoredObjectTests.color, sameIndex: Bool = false) -> String {
        "<Item xsi:type=\"ColoredObject\"><name>Jam</name><itemId>344</itemId><quality>1</quality><stack>2</stack>"
            + "<bigCraftable>false</bigCraftable><colorSameIndexAsParentSheetIndex>\(sameIndex)"
            + "</colorSameIndexAsParentSheetIndex>\(color ?? "")</Item>"
    }

    @Test func coloredObjectReadsAsObject() throws {
        let item = SaveDocument.slots(try nodes(colored()))[0]
        #expect(item.isObject)
        #expect(item.stack == 2)
        #expect(item.quality == 1)
        #expect(item.itemId == "344")
        #expect(item.color == ItemTint(r: 10, g: 143, b: 0, a: 255))
        #expect(item.tintsBase == false)
        #expect(SaveDocument.slots(try nodes(colored(sameIndex: true)))[0].tintsBase)
    }

    @Test func coloredObjectWritesStackAndQuality() throws {
        let items = try nodes(colored())
        var item = SaveDocument.slots(items)[0]
        item.stack = 9
        item.quality = ItemQuality.iridium.rawValue
        SaveDocument.apply([item], to: items)
        #expect(items[0].elements(forName: "stack").first?.stringValue == "9")
        #expect(items[0].elements(forName: "quality").first?.stringValue == "4")
        #expect(items[0].elements(forName: "color").first?.xmlString == (try nodes(colored())[0]).elements(forName: "color").first?.xmlString)
        #expect(items[0].elements(forName: "colorSameIndexAsParentSheetIndex").first?.stringValue == "false")
    }

    @Test func coloredObjectWithoutColor() throws {
        let missing = SaveDocument.slots(try nodes(colored(color: nil)))[0]
        #expect(missing.isObject)
        #expect(missing.color == nil)
        let unreadable = SaveDocument.slots(try nodes(colored(color: "<color><R>x</R><G>1</G><B>2</B><A>3</A></color>")))[0]
        #expect(unreadable.color == nil)
        let outOfRange = SaveDocument.slots(try nodes(colored(color: "<color><R>300</R><G>1</G><B>2</B><A>3</A></color>")))[0]
        #expect(outOfRange.color == nil)
    }
}
