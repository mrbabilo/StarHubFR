import Foundation
import Testing
@testable import StarHubTHCore

/// **B6 inventaire, plan 1 tâche 4 — famille d'une case.** Le `xsi:type` de
/// l'`<Item>` dit sa famille d'icône ; une case hors famille connue (anneau,
/// type inconnu) n'en a pas. La case reste non éditable : nom et icône seulement.
@Suite struct SaveItemFamilyTests {
    private func family(_ type: String, extra: String = "") throws -> ItemFamily? {
        let xml = "<items xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\">"
            + "<Item xsi:type=\"\(type)\"><name>X</name><itemId>12</itemId>\(extra)</Item></items>"
        let nodes = try XMLElement(xmlString: xml).elements(forName: "Item")
        let item = SaveDocument.slots(nodes)[0]
        #expect(item.isObject == false)
        return item.family
    }

    @Test func familyFollowsTheXsiType() throws {
        #expect(try family("MeleeWeapon") == .weapon)
        #expect(try family("Slingshot") == .weapon)
        for tool in ["Axe", "Hoe", "Pickaxe", "WateringCan", "FishingRod", "GenericTool", "MilkPail", "Pan", "Shears", "Wand"] {
            #expect(try family(tool) == .tool, "\(tool)")
        }
        #expect(try family("Hat") == .hat)
        #expect(try family("Boots") == .boots)
        for furniture in ["Furniture", "StorageFurniture", "BedFurniture", "FishTankFurniture", "TV"] {
            #expect(try family(furniture) == .furniture, "\(furniture)")
        }
    }

    @Test func clothingSplitsByType() throws {
        #expect(try family("Clothing", extra: "<clothesType>SHIRT</clothesType>") == .shirt)
        #expect(try family("Clothing", extra: "<clothesType>PANTS</clothesType>") == .pants)
        #expect(try family("Clothing", extra: "<clothesType>AUTRE</clothesType>") == nil)
        #expect(try family("Clothing") == nil)
    }

    @Test func otherItemsHaveNoFamily() throws {
        #expect(try family("CombinedRing") == nil)
        #expect(try family("Inconnu") == nil)
    }

    @Test func ringsAndTorchesAreDrawnAsObjects() throws {
        #expect(try family("Ring") == .objectSprite)
        #expect(try family("Torch") == .objectSprite)
    }

    @Test func clothingReadsItsClothesColor() throws {
        let xml = "<items xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\">"
            + "<Item xsi:type=\"Clothing\"><name>Shirt</name><itemId>1234</itemId><clothesType>SHIRT</clothesType>"
            + "<clothesColor><B>0</B><G>10</G><R>255</R><A>255</A><PackedValue>1</PackedValue></clothesColor></Item></items>"
        let item = SaveDocument.slots(try XMLElement(xmlString: xml).elements(forName: "Item"))[0]
        #expect(item.color == ItemTint(r: 255, g: 10, b: 0, a: 255))
        #expect(item.isObject == false)
    }

    @Test func anObjectReadsItsIngredient() throws {
        let xml = "<items xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\">"
            + "<Item xsi:type=\"Object\"><name>Smoked Fish</name><itemId>SmokedFish</itemId>"
            + "<preservedParentSheetIndex>128</preservedParentSheetIndex></Item></items>"
        let item = SaveDocument.slots(try XMLElement(xmlString: xml).elements(forName: "Item"))[0]
        #expect(item.preservedId == "128")
    }

    @Test func objectsKeepNoFamilyAndStayEditable() throws {
        let xml = "<items xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\">"
            + "<Item xsi:type=\"Object\"><name>Parsnip</name><itemId>24</itemId><stack>3</stack></Item></items>"
        let item = SaveDocument.slots(try XMLElement(xmlString: xml).elements(forName: "Item"))[0]
        #expect(item.family == nil)
        #expect(item.isObject)
    }
}
