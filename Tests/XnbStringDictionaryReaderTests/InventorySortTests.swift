import Foundation
import Testing
@testable import StarHubTHCore

/// **B6 plan 2, tâche 4.** Le tri dans l'ordre du jeu : mêmes cases permutées, jamais fusionnées.
struct InventorySortTests {
    private static let catalog = GameCatalogTests.catalog()

    private static func item(_ id: String, _ name: String, stack: Int, quality: Int = 0, slot: Int = 0) -> InventoryItem {
        InventoryItem(slotIndex: slot, itemId: id, name: name, stack: stack, isObject: true, quality: quality)
    }

    private static func tool(slot: Int = 0) -> InventoryItem {
        var tool = InventoryItem(slotIndex: slot, itemId: "Axe", name: "Axe", stack: 1, isObject: false)
        tool.family = .tool
        return tool
    }

    private static func signature(_ items: [InventoryItem]) -> [String] {
        items.map { "\($0.itemId)|\($0.quality)|\($0.stack)" }.sorted()
    }

    @Test func sortsByCategoryThenQualityThenStack() {
        // 130 Thon (−4), 24 Panais (−75) : −4 avant −75 (catégorie décroissante).
        let items = [Self.item("24", "Parsnip", stack: 3, slot: 0),
                     Self.item("130", "Tuna", stack: 1, slot: 1),
                     Self.item("24", "Parsnip", stack: 5, quality: 2, slot: 2),
                     Self.item("24", "Parsnip", stack: 9, slot: 3)]
        let sorted = InventorySort.sorted(items, catalog: Self.catalog)
        #expect(sorted.map(\.itemId) == ["130", "24", "24", "24"])
        #expect(sorted.dropFirst().map(\.quality) == [2, 0, 0])
        #expect(sorted.dropFirst().map(\.stack) == [5, 9, 3])
    }

    @Test func neverMergesNorChangesQuantities() {
        let items = [Self.item("24", "Parsnip", stack: 3), Self.item("24", "Parsnip", stack: 3), Self.item("130", "Tuna", stack: 7)]
        let sorted = InventorySort.sorted(items, catalog: Self.catalog)
        #expect(sorted.count == 3)
        #expect(Self.signature(sorted) == Self.signature(items))
    }

    @Test func keepsTheSameInstances() {
        let items = [Self.item("24", "Parsnip", stack: 3, slot: 0), Self.item("130", "Tuna", stack: 1, slot: 1)]
        let sorted = InventorySort.sorted(items, catalog: Self.catalog)
        #expect(Set(sorted.map(\.id)) == Set(items.map(\.id)))
    }

    @Test func alreadySortedListIsUnchanged() {
        let sorted = InventorySort.sorted([Self.item("24", "Parsnip", stack: 3), Self.item("130", "Tuna", stack: 1)], catalog: Self.catalog)
        #expect(InventorySort.sorted(sorted, catalog: Self.catalog) == sorted)
    }

    @Test func emptySlotsGoLastAndToolsFirst() {
        let items = [InventoryItem.empty(slot: 0), Self.item("24", "Parsnip", stack: 3, slot: 1), Self.tool(slot: 2),
                     InventoryItem.empty(slot: 3), Self.item("130", "Tuna", stack: 1, slot: 4)]
        let sorted = InventorySort.sorted(items, catalog: Self.catalog)
        #expect(sorted.map(\.itemId) == ["Axe", "130", "24", "", ""])
        #expect(sorted.map(\.slotIndex) == [0, 1, 2, 3, 4])
    }

    @Test func unknownObjectComesAfterKnownOnes() {
        let items = [Self.item("Mod.Unknown", "Zed", stack: 1), Self.item("24", "Parsnip", stack: 1)]
        #expect(InventorySort.sorted(items, catalog: Self.catalog).map(\.itemId) == ["24", "Mod.Unknown"])
    }
}
