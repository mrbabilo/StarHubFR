import Dispatch
import Foundation
import Testing
@testable import StarHubTHCore

/// **A0 — une session d'édition, une lecture.** L'état d'édition d'une partie
/// (formulaire, sac, note) vit dans `SaveEditSession`, gardée par
/// `NavigationStore` : changer de segment ne le perd pas, ouvrir une autre
/// partie en repart à neuf. Le sac et sa référence viennent de la **même**
/// lecture que l'empreinte qui garde l'écriture.
@Suite @MainActor struct SaveEditSessionTests {
    private let xml = """
        <?xml version="1.0" encoding="utf-8"?><SaveGame xmlns:xsi="x"><player><name>Jemila</name>\
        <money>100</money><items><Item xsi:type="Object"><name>Parsnip</name><itemId>24</itemId>\
        <stack>3</stack></Item></items></player></SaveGame>
        """

    /// Les lectures demandées au store, et leur remise, gardées pour les rendre à la main.
    /// Classe, pas variable capturée : la fermeture du chargeur est `@Sendable`.
    private final class ReadSpy: @unchecked Sendable {
        var dones: [(id: String, done: @MainActor @Sendable (SaveContents?) -> Void)] = []
        var loader: SaveContents.Loader { { [self] asked, done in dones.append((asked.id, done)) } }
    }

    private func save(_ folder: String) -> SaveGameInfo {
        makeTestSave(folderName: "A0_\(folder)_\(UUID().uuidString)", fileURL: URL(fileURLWithPath: "/tmp/\(folder)"))
    }

    nonisolated private static func contents() -> SaveContents {
        SaveContents(inventory: [InventoryItem(slotIndex: 0, itemId: "24", name: "Parsnip", stack: 3, isObject: true),
                                 InventoryItem.empty(slot: 1)],
                     stamp: SaveDocument.Stamp(of: Data("x".utf8)))
    }

    @Test func aSessionCountsFieldsSlotsAndNotes() {
        let session = SaveEditSession(save: save("count"), notes: SaveNotesStore())
        #expect(session.changeCount == 0)
        // Sac pas encore lu : rien à écrire pour lui.
        #expect(session.pendingEdits().items == nil)
        session.load(Self.contents())
        // Référence = la lecture elle-même : rien de modifié à l'arrivée.
        #expect(session.changeCount == 0)
        #expect(session.pendingEdits().sheet == nil && session.pendingEdits().items == nil)

        session.draft.money = "4321"
        session.inventory[0].stack = 9
        session.noteText = "à revoir"
        #expect(session.changeCount == 3)
        // Accepté : une case vidée compte 1, même une case déjà vide
        // (`InventoryItem.empty` porte un nouvel `UUID`).
        session.inventory[1] = InventoryItem.empty(slot: 1)
        #expect(session.changeCount == 4)

        let edits = session.pendingEdits()
        #expect(edits.sheet?.money == 4321)
        #expect(edits.items?.first?.edited.stack == 9)
        #expect(edits.items?.first?.read.stack == 3)
    }

    @Test func switchingSegmentsKeepsTheEdits() {
        let reads = ReadSpy()
        let navigation = NavigationStore(loadContents: reads.loader)
        navigation.setEditingSave(save("segments"))
        reads.dones.first?.done(Self.contents())
        let session = navigation.editSession
        session?.draft.money = "1"
        session?.inventory[0].stack = 4
        navigation.saveSegment = .history
        navigation.saveSegment = .details
        #expect(navigation.editSession === session)
        #expect(navigation.editSession?.changeCount == 2)
    }

    @Test func aSecondSaveOpenedDropsTheFirstSession() {
        let reads = ReadSpy()
        let navigation = NavigationStore(loadContents: reads.loader)
        let first = save("first"), second = save("second")
        navigation.setEditingSave(first)
        navigation.editSession?.draft.money = "1"
        navigation.setEditingSave(second)
        #expect(navigation.editingSave?.id == second.id)
        #expect(navigation.editSession?.changeCount == 0)
        // La lecture de la première, arrivée en retard, n'atterrit pas.
        reads.dones.first { $0.id == first.id }?.done(Self.contents())
        #expect(navigation.editSession?.loaded == nil)
        #expect(navigation.editSession?.inventory.isEmpty == true)
    }

    @Test func expectedStampIsAskedOnlyForBagEditsWithoutConfirmedOverwrite() {
        let session = SaveEditSession(save: save("stamp"), notes: SaveNotesStore())
        session.load(Self.contents())
        #expect(session.expectedStamp(overwriteNewer: false) == nil)
        session.inventory[0].stack = 9
        #expect(session.expectedStamp(overwriteNewer: false) == session.loaded?.stamp)
        #expect(session.expectedStamp(overwriteNewer: true) == nil)
    }

    nonisolated private static func chest(_ id: String, stack: Int) -> SaveChest {
        SaveChest(id: id, location: "Farm", tileX: 0, tileY: 0, name: "Chest", kind: .placed,
                  items: [InventoryItem(slotIndex: 0, itemId: "388", name: "Wood", stack: stack, isObject: true),
                          InventoryItem.empty(slot: 1)],
                  isEditable: true)
    }

    @Test func chestSlotsAreCountedByChestIdAndWrittenOnlyWhenChanged() throws {
        let session = SaveEditSession(save: save("chests"), notes: SaveNotesStore())
        var contents = Self.contents()
        contents.chests = [Self.chest("Farm@1,1", stack: 5), Self.chest("Farm@2,2", stack: 8)]
        session.load(contents)
        #expect(session.pendingEdits().chests == nil)
        #expect(session.expectedStamp(overwriteNewer: false) == nil)

        // Matched by id, not by position: reordering changes nothing.
        session.chests.reverse()
        #expect(session.changeCount == 0)
        #expect(session.pendingEdits().chests == nil)

        let index = try #require(session.chests.firstIndex { $0.id == "Farm@2,2" })
        session.chests[index].items[0].stack = 3
        session.chests[index].items[1] = InventoryItem.empty(slot: 1)
        #expect(session.changeCount == 2)
        let edits = session.pendingEdits()
        #expect(edits.items == nil && edits.sheet == nil)
        #expect(edits.chests.map { Array($0.keys) } == ["Farm@2,2"])
        #expect(edits.chests?["Farm@2,2"]?.map(\.edited.stack) == [3, 0])
        // Coffre seul modifié : l'écriture garde l'empreinte de la lecture.
        #expect(session.expectedStamp(overwriteNewer: false) == session.loaded?.stamp)
        #expect(session.expectedStamp(overwriteNewer: true) == nil)
    }

    @Test func theStampComesFromTheSameReadAsTheContents() throws {
        let env = TestEnvironment()
        defer { env.cleanup() }
        let info = try env.makeSave(named: "A0_Stamp", content: xml)
        let manager = SaveManager(isGameRunning: { false })
        var contents = try #require(manager.fetchContents(for: info))
        #expect(contents.stamp == SaveDocument.Stamp.current(of: info.fileURL))
        #expect(contents.inventory.first?.stack == 3)

        // Une partie plus récente posée après la lecture : l'écriture du sac
        // lu refuse, l'empreinte retenue est celle de cette lecture.
        let newer = xml.replacingOccurrences(of: "<money>100</money>", with: "<money>5000</money>")
        try Data(newer.utf8).write(to: info.fileURL)
        #expect(contents.stamp != SaveDocument.Stamp.current(of: info.fileURL))
        let read = contents.inventory
        contents.inventory[0].stack = 9
        #expect(throws: SaveDocument.Failure.changedOnDisk) {
            try manager.writeEdits(info: info, sheet: nil, items: SlotEdit.changes(contents.inventory, from: read),
                                   chests: nil, expected: contents.stamp)
        }
    }
    /// B4 — le catalogue du jeu se lit une fois par session et ne change que
    /// le nom affiché.
    @Test func theCatalogIsLoadedOnceAndOnlyRenamesForDisplay() async {
        let session = SaveEditSession(save: save("catalog"), notes: SaveNotesStore())
        session.load(Self.contents())
        #expect(session.displayName(session.inventory[0]) == "Parsnip")
        let objects = XnbValue.dictionary([XnbPair(key: .string("24"), value: .object([
            "Name": .string("Parsnip"), "DisplayName": .string("Panais"), "Category": .int(-75)]))])
        let catalog = GameCatalog.build(objects: objects, bigCraftables: .dictionary([]), language: "fr") { _ in nil }
        await session.loadCatalog({ .success(catalog) }, icons: { _ in ItemIconSheets(sheets: [:]) },
                                   mods: { ContentPatcherObjects() })
        await session.loadCatalog({ .failure(.gameNotFound) }, icons: { _ in ItemIconSheets(sheets: [:]) },
                                   mods: { ContentPatcherObjects() })
        #expect(session.displayName(session.inventory[0]) == "Panais")
        #expect(session.catalogProblem == nil)
        #expect(session.inventory[0].name == "Parsnip")
        #expect(session.changeCount == 0)
    }

    /// B6-C3 — les planches d'icônes arrivent après un catalogue réussi
    /// seulement, l'icône se coupe à la demande.
    @Test func iconsLoadAfterTheCatalog() async {
        let session = SaveEditSession(save: save("icons"), notes: SaveNotesStore())
        session.load(Self.contents())
        // Ni catalogue ni planches arrivés : pas d'icône.
        #expect(session.icon(session.inventory[0]) == nil)
        let objects = XnbValue.dictionary([XnbPair(key: .string("24"), value: .object([
            "Name": .string("Parsnip"), "DisplayName": .string("Panais"), "Category": .int(-75),
            "SpriteIndex": .int(0)]))])
        let catalog = GameCatalog.build(objects: objects, bigCraftables: .dictionary([]), language: "fr") { _ in nil }
        let sheet = XnbTexture(width: 32, height: 32, rgba: [UInt8](repeating: 255, count: 32 * 32 * 4))
        await session.loadCatalog({ .success(catalog) }, icons: { _ in
            ItemIconSheets(sheets: ["Maps/springobjects": sheet])
        }, mods: { ContentPatcherObjects() })
        #expect(session.icon(session.inventory[0]) != nil)
    }

    /// Revue finale B6-C — la clé de cache est consultée **avant** la
    /// découpe : deux appels rendent la même instance `CGImage`, pas une
    /// découpe neuve à chaque évaluation du corps des vues.
    @Test func theIconCacheReturnsTheSameImage() async {
        let session = SaveEditSession(save: save("iconcache"), notes: SaveNotesStore())
        session.load(Self.contents())
        let objects = XnbValue.dictionary([XnbPair(key: .string("24"), value: .object([
            "Name": .string("Parsnip"), "DisplayName": .string("Panais"), "Category": .int(-75),
            "SpriteIndex": .int(0)]))])
        let catalog = GameCatalog.build(objects: objects, bigCraftables: .dictionary([]), language: "fr") { _ in nil }
        let sheet = XnbTexture(width: 32, height: 32, rgba: [UInt8](repeating: 255, count: 32 * 32 * 4))
        await session.loadCatalog({ .success(catalog) }, icons: { _ in
            ItemIconSheets(sheets: ["Maps/springobjects": sheet])
        }, mods: { ContentPatcherObjects() })
        let first = session.icon(session.inventory[0])
        let second = session.icon(session.inventory[0])
        #expect(first != nil)
        #expect(first === second)
    }

    /// B6-C3 — catalogue en échec : aucune planche lue, l'icône reste
    /// absente, la ligne d'erreur suffit.
    @Test func noIconsWithoutACatalog() async {
        let spy = CallSpy()
        let session = SaveEditSession(save: save("noicons"), notes: SaveNotesStore())
        session.load(Self.contents())
        await session.loadCatalog({ .failure(.gameNotFound) }, icons: { _ in
            spy.aCall()
            return ItemIconSheets(sheets: [:])
        }, mods: { ContentPatcherObjects() })
        #expect(spy.calls == 0)
        #expect(session.catalogProblem == .gameNotFound)
        #expect(session.icon(session.inventory[0]) == nil)
    }

    // MARK: - Les mods après le jeu (B6-D2b)

    /// Deux cases : l'une du jeu (nommée par le catalogue dès son arrivée),
    /// l'autre d'un mod (nom de la partie jusqu'à la fusion).
    nonisolated private static func twoItems() -> SaveContents {
        SaveContents(inventory: [InventoryItem(slotIndex: 0, itemId: "24", name: "Parsnip", stack: 3, isObject: true),
                                 InventoryItem(slotIndex: 1, itemId: "A_Fig", name: "ModFig", stack: 1, isObject: true)],
                     stamp: SaveDocument.Stamp(of: Data("x".utf8)))
    }

    /// Le catalogue du jeu seul : le Panais traduit, aucun objet de mod.
    nonisolated private static func gameCatalog() -> GameCatalog {
        let objects = XnbValue.dictionary([XnbPair(key: .string("24"), value: .object([
            "Name": .string("Parsnip"), "DisplayName": .string("Panais"), "Category": .int(-75),
            "SpriteIndex": .int(0)]))])
        return GameCatalog.build(objects: objects, bigCraftables: .dictionary([]), language: "fr") { _ in nil }
    }

    /// Les objets d'un pack Content Patcher : un identifiant commun avec le
    /// jeu (le mod ne doit pas l'emporter) et un objet nouveau.
    nonisolated private static func modObjects() -> ContentPatcherObjects {
        var mods = ContentPatcherObjects()
        mods.objects["24"] = GameCatalog.Entry(id: "24", displayName: "Panais de mod", texture: "Mods/A/Objects",
                                               spriteIndex: 99, category: 0)
        mods.objects["A_Fig"] = GameCatalog.Entry(id: "A_Fig", displayName: "Figue", texture: "Mods/A/Objects",
                                                  spriteIndex: 3, category: -75)
        return mods
    }

    /// Une planche d'objets de 32×32, aux pixels uniformes donnés.
    nonisolated private static func sheet(_ pixel: UInt8) -> XnbTexture {
        XnbTexture(width: 32, height: 32, rgba: [UInt8](repeating: pixel, count: 32 * 32 * 4))
    }

    /// B6-D2b — les noms du jeu arrivent avant ceux des mods : pendant que
    /// le balayage des mods attend, le Panais du jeu est déjà affiché et
    /// coupé en icône, l'objet de mod garde son nom de partie ; au signal,
    /// la fusion le nomme — et l'icône du jeu déjà en cache reste la même
    /// instance (le cache survit à la fusion).
    @Test func gameNamesArriveBeforeModNames() async {
        let session = SaveEditSession(save: save("mods"), notes: SaveNotesStore())
        session.load(Self.twoItems())
        // Le balayage des mods attend un signal : entré, il bloque — le test
        // observe l'état entre les deux phases, sans sommeil. Attente bornée :
        // si `mods` part avant que le jeu soit posé (ou jamais), le test
        // échoue au lieu de pendre.
        let entered = DispatchSemaphore(value: 0), release = DispatchSemaphore(value: 0)
        let task = Task {
            await session.loadCatalog({ .success(Self.gameCatalog()) },
                                      icons: { catalog in
                // Premier passage : le jeu seul ; second : la fusion. Deux
                // planches distinctes — une icône recoupée après la fusion
                // serait une autre instance.
                catalog.objects.count == 1 ? ItemIconSheets(sheets: ["Maps/springobjects": Self.sheet(255)])
                                           : ItemIconSheets(sheets: ["Maps/springobjects": Self.sheet(64)])
            }, mods: {
                entered.signal()
                release.wait()
                return Self.modObjects()
            })
        }
        let started = await Task.detached(priority: .utility) {
            entered.wait(timeout: .now() + 10) != .timedOut
        }.value
        guard started else {
            release.signal()  // libère un balayage parti en retard, s'il y en a un
            await task.value
            Issue.record("les mods sont balayés avant que le catalogue du jeu soit posé, ou jamais")
            return
        }
        let gameIcon = session.icon(session.inventory[0])
        #expect(session.displayName(session.inventory[0]) == "Panais")  // le jeu, déjà posé
        #expect(session.displayName(session.inventory[1]) == "ModFig")  // le mod, pas encore fusionné
        #expect(gameIcon != nil)
        #expect(session.modsLoaded == false)
        release.signal()
        await task.value
        #expect(session.displayName(session.inventory[1]) == "Figue")  // fusionné
        #expect(session.modsLoaded == true)
        #expect(session.icon(session.inventory[0]) === gameIcon)
    }

    /// B6-D2b — catalogue en échec : `mods` jamais appelé, la fusion est
    /// abandonnée — pas pendante.
    @Test func modsAreNotScannedWhenTheCatalogFails() async {
        let spy = CallSpy()
        let session = SaveEditSession(save: save("nomods"), notes: SaveNotesStore())
        session.load(Self.twoItems())
        await session.loadCatalog({ .failure(.gameNotFound) }, icons: { _ in ItemIconSheets(sheets: [:]) },
                                  mods: { spy.aCall(); return ContentPatcherObjects() })
        #expect(spy.calls == 0)
        #expect(session.catalogProblem == .gameNotFound)
        #expect(session.modsLoaded == true)
    }

    /// B6-D2b — la fusion garde l'entrée du jeu sur un identifiant commun,
    /// ajoute celle du mod, et relit les planches sur le catalogue fusionné.
    @Test func theGameEntryWinsAfterMerging() async {
        let session = SaveEditSession(save: save("merge"), notes: SaveNotesStore())
        session.load(Self.twoItems())
        // Le chargeur de planches relève le compte d'objets des catalogues
        // reçus : le jeu seul, puis la fusion.
        let counts = CatalogCountSpy()
        await session.loadCatalog({ .success(Self.gameCatalog()) },
                                  icons: { catalog in
                                      counts.remember(catalog)
                                      return ItemIconSheets(sheets: [:])
                                  },
                                  mods: { Self.modObjects() })
        #expect(session.displayName(session.inventory[0]) == "Panais")
        #expect(session.displayName(session.inventory[1]) == "Figue")
        #expect(session.catalog?.objects.keys.sorted() == ["24", "A_Fig"])
        #expect(session.modsLoaded == true)
        #expect(counts.counts == [1, 2])
    }

    /// Éditeur ouvert avant la fin du scan des mods : la première fusion est
    /// vide, la liste arrive ensuite — `mergeLateMods` nomme alors l'objet de
    /// mod ; une fois fait, un rappel ne relit plus rien.
    @Test func catalogMergesModsArrivingLater() async {
        let session = SaveEditSession(save: save("late"), notes: SaveNotesStore())
        session.load(Self.twoItems())
        let spy = CallSpy()
        // Avant la fin du premier chargement : sans effet.
        await session.mergeLateMods(mods: { spy.aCall(); return Self.modObjects() },
                                    icons: { _ in ItemIconSheets(sheets: [:]) })
        #expect(spy.calls == 0)
        await session.loadCatalog({ .success(Self.gameCatalog()) }, icons: { _ in ItemIconSheets(sheets: [:]) },
                                  mods: { ContentPatcherObjects() })
        #expect(session.displayName(session.inventory[1]) == "ModFig")
        await session.mergeLateMods(mods: { spy.aCall(); return Self.modObjects() },
                                    icons: { _ in ItemIconSheets(sheets: [:]) })
        #expect(session.displayName(session.inventory[1]) == "Figue")
        #expect(session.displayName(session.inventory[0]) == "Panais")
        await session.mergeLateMods(mods: { spy.aCall(); return Self.modObjects() },
                                    icons: { _ in ItemIconSheets(sheets: [:]) })
        #expect(spy.calls == 1)
    }

    /// Compteur d'appels d'une fermeture `@Sendable` (planches, mods) : la
    /// fermeture court sur une tâche détachée, le compteur vit sous verrou.
    private final class CallSpy: @unchecked Sendable {
        private let lock = NSLock()
        private var count = 0

        var calls: Int {
            lock.lock(); defer { lock.unlock() }
            return count
        }

        func aCall() {
            lock.lock(); defer { lock.unlock() }
            count += 1
        }
    }

    /// Compte d'objets des catalogues passés au chargeur de planches : la
    /// fermeture `@Sendable` court sur une tâche détachée, le relevé vit
    /// sous verrou.
    private final class CatalogCountSpy: @unchecked Sendable {
        private let lock = NSLock()
        private var seen: [Int] = []

        var counts: [Int] {
            lock.lock(); defer { lock.unlock() }
            return seen
        }

        func remember(_ catalog: GameCatalog) {
            lock.lock(); defer { lock.unlock() }
            seen.append(catalog.objects.count)
        }
    }
}
