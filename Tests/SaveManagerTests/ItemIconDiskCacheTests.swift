import Foundation
import Testing
@testable import StarHubTHCore

/// Les icônes découpées gardées sur disque (`ItemIconMemory.icon`) : une mémoire neuve
/// (un nouveau lancement) les reprend sans redécouper tant que la planche source garde
/// sa date et son chemin ; une planche changée ou absente fait redécouper.
@Suite struct ItemIconDiskCacheTests {
    private struct Fixture {
        let home: URL
        let content: URL
        let disk: ItemIconDiskCache
        init() throws {
            home = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            content = home.appendingPathComponent("Content")
            try FileManager.default.createDirectory(at: content.appendingPathComponent("Maps"), withIntermediateDirectories: true)
            try Data("xnb".utf8).write(to: content.appendingPathComponent("Maps/springobjects.xnb"))
            disk = ItemIconDiskCache(file: home.appendingPathComponent("icons.plist"))
        }
        func remove() { try? FileManager.default.removeItem(at: home) }
    }

    private static func icon(_ value: UInt8) -> ItemIcon {
        ItemIcon(width: 1, height: 1, rgba: [value, value, value, 255], key: "Maps/springobjects#24#16")
    }

    private static func ask(_ memory: ItemIconMemory, _ f: Fixture, cut: () -> ItemIcon?) -> ItemIcon? {
        memory.icon(key: "Maps/springobjects#24#16", sheet: "Maps/springobjects", gameContent: f.content,
                    modTextures: [:], cut: cut)
    }

    @Test func aNewMemoryTakesTheIconFromDisk() throws {
        let f = try Fixture()
        defer { f.remove() }
        let first = ItemIconMemory(iconDisk: f.disk)
        #expect(Self.ask(first, f) { Self.icon(7) }?.rgba[0] == 7)
        first.persistIcons()
        let relaunched = ItemIconMemory(iconDisk: f.disk)
        var cuts = 0
        let again = Self.ask(relaunched, f) { cuts += 1; return Self.icon(9) }
        #expect(again?.rgba[0] == 7)
        #expect(cuts == 0)
    }

    @Test func aChangedSheetIsCutAgain() throws {
        let f = try Fixture()
        defer { f.remove() }
        let first = ItemIconMemory(iconDisk: f.disk)
        _ = Self.ask(first, f) { Self.icon(7) }
        first.persistIcons()
        try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSinceNow: 120)],
                                              ofItemAtPath: f.content.appendingPathComponent("Maps/springobjects.xnb").path)
        let relaunched = ItemIconMemory(iconDisk: f.disk)
        #expect(Self.ask(relaunched, f) { Self.icon(9) }?.rgba[0] == 9)
    }

    @Test func aSheetWithoutSourceIsNeverKept() throws {
        let f = try Fixture()
        defer { f.remove() }
        let memory = ItemIconMemory(iconDisk: f.disk)
        var cuts = 0
        for _ in 0..<2 {
            _ = memory.icon(key: "Mods/X#0#16", sheet: "Mods/X", gameContent: f.content, modTextures: [:]) {
                cuts += 1
                return Self.icon(3)
            }
        }
        #expect(cuts == 2)
        memory.persistIcons()
        #expect(ItemIconDiskCache(file: f.disk.file).load().isEmpty)
    }

    @Test func aDamagedFileIsIgnored() throws {
        let f = try Fixture()
        defer { f.remove() }
        try Data("abîmé".utf8).write(to: f.disk.file)
        #expect(f.disk.load().isEmpty)
    }
}
