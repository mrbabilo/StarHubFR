import Foundation
import Testing
@testable import StarHubTHCore

/// **Mesure, hors gate** — couverture des icônes de l'éditeur sur une vraie partie.
/// Ne tourne qu'avec `STARHUB_MEASURE_SAVE` (chemin du fichier de partie) et
/// `STARHUB_MEASURE_GAMEDIR` (dossier `Contents/MacOS` du jeu). Range chaque case
/// non vide du sac et des coffres par cause d'icône manquante, et chronomètre
/// catalogue et planches. Ne lit que ; n'écrit rien.
@Suite struct ItemIconCoverageMeasure {
    private static let env = ProcessInfo.processInfo.environment

    @Test(.enabled(if: env["STARHUB_MEASURE_SAVE"] != nil && env["STARHUB_MEASURE_GAMEDIR"] != nil))
    func measureIconCoverage() throws {
        let saveURL = URL(fileURLWithPath: try #require(Self.env["STARHUB_MEASURE_SAVE"]))
        let gameDir = try #require(Self.env["STARHUB_MEASURE_GAMEDIR"])
        let content = try #require(GameCatalog.contentFolder(gameDir: gameDir))
        let clock = ContinuousClock()

        var catalog: GameCatalog?
        let catalogTime = clock.measure { catalog = try? GameCatalog.load(gameContent: content, language: "fr").get() }
        let base = try #require(catalog)
        // Mods Content Patcher fusionnés, comme dans l'app (packs désactivés compris).
        var game = base
        let modsTime = clock.measure {
            let list = ModScanner().scan(gameDir: gameDir, installedModDate: { _ in nil },
                                         onProgress: { _ in }, log: { _ in }).mods
            if let root = GameCatalog.modsFolder(gameDir: gameDir)?.path {
                game = base.merging(ContentPatcherObjects.read(mods: list, modsRoot: root, language: "fr"))
            }
        }
        print("MESURE mods \(modsTime) : \(game.objects.count - base.objects.count) objets, "
              + "\(game.bigCraftables.count - base.bigCraftables.count) gros objets ajoutés")
        var sheets = ItemIconSheets(sheets: [:])
        sheets = ItemIconSheets(gameContent: content, catalog: game, memory: ItemIconMemory())

        let document = try SaveDocument(contentsOf: saveURL)
        let slots = (document.inventory() ?? []) + document.chests().flatMap(\.items)
        // Planches lues à la demande : le temps est celui de toutes les icônes de la partie.
        let sheetsTime = clock.measure { for item in slots { _ = sheets.icon(for: item, in: game) } }
        var buckets: [String: [String]] = [:]
        for item in slots where item.isObject || !item.name.isEmpty {
            let reason: String
            if let entry = game.entry(for: item) {
                let sheet = ItemIconSheets.sheetName(for: entry, bigCraftable: item.isBigCraftable)
                if sheets.sheet(named: sheet) == nil { reason = "planche absente ou illisible : \(sheet)" }
                else if sheets.icon(for: item, in: game) == nil { reason = "hors planche : \(sheet)" }
                else { reason = "OK" }
            } else if !item.isObject && !item.isBigCraftable {
                reason = "non-objet (arme, outil, vêtement, meuble…)"
            } else {
                reason = item.isBigCraftable ? "gros objet absent du catalogue du jeu" : "objet absent du catalogue du jeu"
            }
            buckets[reason, default: []].append("\(item.itemId) \(item.name)")
        }
        print("MESURE catalogue \(catalogTime), planches \(sheetsTime), \(slots.count) cases")
        for (reason, items) in buckets.sorted(by: { $0.value.count > $1.value.count }) {
            print("MESURE \(items.count) × \(reason) — ex. \(Array(Set(items)).sorted().prefix(12).joined(separator: " | "))")
        }
    }
}
