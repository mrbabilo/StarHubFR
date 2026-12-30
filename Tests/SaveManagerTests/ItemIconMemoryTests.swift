import Dispatch
import Foundation
import Testing
@testable import StarHubTHCore

/// **B6 inventaire, plan 1 tâche 1 — planches à la demande.** Une planche se
/// lit à la première demande puis se garde pour tout le processus ; le
/// catalogue du jeu aussi, par dossier et langue.
@Suite struct ItemIconMemoryTests {
    /// Compte les lectures demandées au lecteur injecté.
    private final class Reads: @unchecked Sendable {
        private let lock = NSLock()
        private var names: [String] = []
        func add(_ name: String) { lock.lock(); names.append(name); lock.unlock() }
        var count: Int { lock.lock(); defer { lock.unlock() }; return names.count }
    }

    private static let texture = XnbTexture(width: 16, height: 16, rgba: [UInt8](repeating: 1, count: 16 * 16 * 4))
    private static let content = URL(fileURLWithPath: "/jeu/Content")

    private func memory(_ reads: Reads, present: Set<String> = ["Maps/springobjects"]) -> ItemIconMemory {
        ItemIconMemory(reader: { name, _, _ in
            reads.add(name)
            return present.contains(name) ? Self.texture : nil
        })
    }

    @Test func secondSessionReusesSheets() {
        let reads = Reads()
        let memory = memory(reads)
        let first = memory.sheet(named: "Maps/springobjects", gameContent: Self.content, modTextures: [:])
        let second = memory.sheet(named: "Maps/springobjects", gameContent: Self.content, modTextures: [:])
        #expect(first == Self.texture)
        #expect(second == Self.texture)
        #expect(reads.count == 1)
    }

    @Test func missingSheetRememberedAsAbsent() {
        let reads = Reads()
        let memory = memory(reads)
        #expect(memory.sheet(named: "Mods/Nope", gameContent: Self.content, modTextures: [:]) == nil)
        #expect(memory.sheet(named: "Mods/Nope", gameContent: Self.content, modTextures: [:]) == nil)
        #expect(reads.count == 1)
    }

    @Test func concurrentSheetRequestReadsOnce() {
        let reads = Reads()
        let memory = memory(reads)
        DispatchQueue.concurrentPerform(iterations: 32) { _ in
            _ = memory.sheet(named: "Maps/springobjects", gameContent: Self.content, modTextures: [:])
        }
        #expect(reads.count == 1)
    }

    @Test func aChangedGameFolderReadsAgain() {
        let reads = Reads()
        let memory = memory(reads)
        _ = memory.sheet(named: "Maps/springobjects", gameContent: Self.content, modTextures: [:])
        _ = memory.sheet(named: "Maps/springobjects", gameContent: URL(fileURLWithPath: "/autre/Content"), modTextures: [:])
        #expect(reads.count == 2)
    }

    @Test func aChangedModTextureReadsAgain() {
        let reads = Reads()
        let memory = memory(reads, present: ["Mods/A"])
        let key = ContentPatcherObjects.assetKey("Mods/A")
        _ = memory.sheet(named: "Mods/A", gameContent: Self.content, modTextures: [key: URL(fileURLWithPath: "/a.png")])
        _ = memory.sheet(named: "Mods/A", gameContent: Self.content, modTextures: [key: URL(fileURLWithPath: "/b.png")])
        #expect(reads.count == 2)
    }

    @Test func memoryKeyedByGameDirAndLanguage() {
        let memory = ItemIconMemory(reader: { _, _, _ in nil })
        let loads = Reads()
        let loader: @Sendable () -> Result<GameCatalog, CatalogProblem> = {
            loads.add("load")
            return .success(GameCatalog.build(objects: .dictionary([]), bigCraftables: .dictionary([]),
                                              language: "fr") { _ in nil })
        }
        _ = memory.catalog(gameDir: "/jeu", language: "fr", load: loader)
        _ = memory.catalog(gameDir: "/jeu", language: "fr", load: loader)
        #expect(loads.count == 1)
        _ = memory.catalog(gameDir: "/jeu", language: "en", load: loader)
        #expect(loads.count == 2)
        _ = memory.catalog(gameDir: "/autre", language: "en", load: loader)
        #expect(loads.count == 3)
    }

    @Test func aFailedCatalogIsNotKept() {
        let memory = ItemIconMemory(reader: { _, _, _ in nil })
        let loads = Reads()
        let loader: @Sendable () -> Result<GameCatalog, CatalogProblem> = {
            loads.add("load")
            return .failure(.gameNotFound)
        }
        _ = memory.catalog(gameDir: "/jeu", language: "fr", load: loader)
        _ = memory.catalog(gameDir: "/jeu", language: "fr", load: loader)
        #expect(loads.count == 2)
    }
}
