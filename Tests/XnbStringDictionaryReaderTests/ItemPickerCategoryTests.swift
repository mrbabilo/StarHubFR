import Foundation
import Testing
@testable import StarHubTHCore

/// **B6 plan 2, tâche 2.** Les familles du sélecteur d'objets neufs.
struct ItemPickerCategoryTests {
    private static func entry(category: Int) -> GameCatalog.Entry {
        GameCatalog.Entry(id: "1", displayName: "X", texture: nil, spriteIndex: 0, category: category)
    }

    @Test func gameCategoriesMapToFamilies() {
        #expect(ItemPickerCategory.category(of: Self.entry(category: -75), isBigCraftable: false, isMod: false) == .crops)
        #expect(ItemPickerCategory.category(of: Self.entry(category: -4), isBigCraftable: false, isMod: false) == .fish)
        #expect(ItemPickerCategory.category(of: Self.entry(category: -26), isBigCraftable: false, isMod: false) == .artisan)
        #expect(ItemPickerCategory.category(of: Self.entry(category: -7), isBigCraftable: false, isMod: false) == .cooking)
    }

    @Test func bigCraftableWinsOverItsCategory() {
        #expect(ItemPickerCategory.category(of: Self.entry(category: -9), isBigCraftable: true, isMod: false) == .bigCraftables)
    }

    @Test func modWinsOverEverything() {
        #expect(ItemPickerCategory.category(of: Self.entry(category: -75), isBigCraftable: false, isMod: true) == .mods)
        #expect(ItemPickerCategory.category(of: Self.entry(category: -9), isBigCraftable: true, isMod: true) == .mods)
    }

    @Test func unknownCategoryIsOther() {
        #expect(ItemPickerCategory.category(of: Self.entry(category: 42), isBigCraftable: false, isMod: false) == .other)
        #expect(ItemPickerCategory.category(of: Self.entry(category: 0), isBigCraftable: false, isMod: false) == .other)
    }

    @Test func everyCaseHasADistinctKey() {
        let keys = ItemPickerCategory.allCases.map(\.localizedKey)
        #expect(Set(keys).count == keys.count)
    }
}
