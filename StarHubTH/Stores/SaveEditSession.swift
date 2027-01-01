import CoreGraphics
import Foundation
import Observation

/// L'édition d'une partie ouverte (A0) : le formulaire, le sac, l'étiquette et
/// la note, et **la** lecture dont ils partent. Gardée par `NavigationStore`,
/// pas par la vue : changer de segment ne perd rien, ouvrir une autre partie
/// repart d'une session neuve.
///
/// La copie de référence du sac est la lecture elle-même (`loaded`) : les
/// `InventoryItem` portent un `UUID`, une seconde lecture compterait toutes
/// les cases comme modifiées. Revers accepté : une case vidée compte 1, même
/// une case déjà vide.
@MainActor @Observable
final class SaveEditSession {
    let save: SaveGameInfo
    var draft: SaveFarmerDraft
    var noteTag: String
    var noteText: String
    /// Le sac édité ; vide jusqu'à l'arrivée de la lecture.
    var inventory: [InventoryItem] = []
    /// Les coffres lus avec le sac (A1), édités par l'écran des coffres (A4) ; même référence que le sac.
    var chests: [SaveChest] = []
    /// La lecture d'origine ; `nil` tant qu'elle n'est pas arrivée, ou si elle a échoué.
    private(set) var loaded: SaveContents?
    /// B4 — les noms des objets dans la langue du jeu, lus une fois par session ;
    /// `nil` tant qu'ils ne sont pas arrivés, ou si la lecture a échoué (`catalogProblem`).
    private(set) var catalog: GameCatalog? {
        didSet { pickerCache = nil }
    }
    /// B6 plan 2 — les objets créables du sélecteur, calculés à la première demande et
    /// oubliés à chaque nouveau catalogue (fusion des mods) : `pickableEntries`.
    @ObservationIgnored var pickerCache: [PickerEntry]?
    private(set) var catalogProblem: CatalogProblem?
    private var catalogRequested = false
    /// B6-C3 — les planches d'icônes, lues juste après un catalogue réussi ;
    /// `nil` tant qu'elles ne sont pas arrivées, ou si le catalogue a échoué.
    private(set) var iconSheets: ItemIconSheets?
    /// B6-D2b — vrai dès que la fusion des objets des mods est faite ou
    /// abandonnée (catalogue en échec) ; aucune UI ne l'affiche encore.
    private(set) var modsLoaded = false
    /// Le catalogue du jeu seul, gardé pour refaire la fusion si la liste des
    /// mods arrive après la première (`mergeLateMods`).
    private(set) var gameCatalog: GameCatalog?
    /// Vrai quand la dernière fusion n'a trouvé aucun objet de mod.
    private var modsMergeWasEmpty = false
    /// Les images déjà découpées, par clé d'icône
    /// (`ItemIconSheets.iconKey`) : appelée depuis le corps des vues, la
    /// découpe ne doit rien republier.
    @ObservationIgnored private var iconCache: [String: CGImage] = [:]
    /// Lue à chaque décompte, pas figée : le choix d'un avatar enregistre la
    /// note en cours, qui cesse alors de compter.
    private let notes: SaveNotesStore

    init(save: SaveGameInfo, notes: SaveNotesStore = .shared) {
        self.save = save
        self.notes = notes
        draft = SaveFarmerDraft(save)
        let note = notes.note(for: save.folderName)
        noteTag = note.tag
        noteText = note.note
    }

    /// Pose la lecture : la référence et le sac édité en partent ensemble.
    func load(_ contents: SaveContents) {
        loaded = contents
        inventory = contents.inventory
        chests = contents.chests
    }

    /// Lit le catalogue une seule fois, hors du fil principal ; le résultat est
    /// posé ici, sur l'acteur principal. Un second appel ne relit rien. Les
    /// planches d'icônes suivent, dans une seconde tâche détachée, **après un
    /// catalogue réussi seulement** : un catalogue en échec n'en lit aucune.
    /// B6-D2b — les objets des mods arrivent **ensuite**, dans leur propre
    /// tâche détachée : les noms et icônes du jeu sont posés pendant que le
    /// dossier `Mods` se balaye. Non vides, ils fusionnent — le jeu l'emporte —
    /// et les planches se relisent sur le catalogue fusionné ; le cache
    /// d'icônes reste : ses clés du jeu ne bougent pas. Un catalogue en échec
    /// n'appelle jamais `mods` : la fusion est abandonnée.
    func loadCatalog(_ loader: @escaping @Sendable () -> Result<GameCatalog, CatalogProblem>,
                     icons: @escaping @Sendable (GameCatalog) -> ItemIconSheets,
                     mods: @escaping @Sendable () -> ContentPatcherObjects) async {
        guard !catalogRequested else { return }
        catalogRequested = true
        switch await Task.detached(priority: .utility, operation: loader).value {
        case .success(let loaded):
            catalog = loaded
            gameCatalog = loaded
            await install(await Task.detached(priority: .utility, operation: { icons(loaded) }).value, for: loaded)
            await merge(mods: mods, icons: icons)
            modsLoaded = true
        case .failure(let problem):
            catalogProblem = problem
            modsLoaded = true
        }
    }

    /// Fusionne les objets des mods dans le catalogue du jeu et relit les
    /// planches sur le résultat ; sans objet de mod, rien ne change.
    private func merge(mods: @escaping @Sendable () -> ContentPatcherObjects,
                       icons: @escaping @Sendable (GameCatalog) -> ItemIconSheets) async {
        guard let base = gameCatalog else { return }
        let scanned = await Task.detached(priority: .utility, operation: mods).value
        modsMergeWasEmpty = scanned.isEmpty
        guard !scanned.isEmpty else { return }
        let merged = base.merging(scanned)
        catalog = merged
        await install(await Task.detached(priority: .utility, operation: { icons(merged) }).value, for: merged)
    }

    /// Pose les planches après avoir préparé, hors du fil principal, les icônes du sac et
    /// des coffres (reprises du disque ou découpées, puis écrites) : les vues les trouvent
    /// prêtes au lieu de lire les planches pendant l'affichage.
    private func install(_ sheets: ItemIconSheets, for catalog: GameCatalog) async {
        let items = inventory + chests.flatMap(\.items)
        let made = await Task.detached(priority: .utility) { () -> [String: ItemIcon] in
            var out: [String: ItemIcon] = [:]
            for item in items {
                guard let key = ItemIconSheets.iconKey(for: item, in: catalog), out[key] == nil,
                      let icon = sheets.icon(for: item, in: catalog) else { continue }
                out[key] = icon
            }
            sheets.persist()
            return out
        }.value
        for (key, icon) in made where iconCache[key] == nil {
            if let image = icon.cgImage() { iconCache[key] = image }
        }
        iconSheets = sheets
    }

    /// La liste des mods de l'app arrive parfois après l'ouverture de
    /// l'éditeur : la première fusion est alors vide. À rappeler quand la
    /// liste est là ; ne fait rien tant que la première fusion n'est pas
    /// finie, ou si elle a déjà trouvé des objets de mod.
    func mergeLateMods(mods: @escaping @Sendable () -> ContentPatcherObjects,
                       icons: @escaping @Sendable (GameCatalog) -> ItemIconSheets) async {
        guard modsLoaded, modsMergeWasEmpty else { return }
        await merge(mods: mods, icons: icons)
    }

    /// Le nom affiché d'une case : celui du jeu s'il le connaît, sinon celui de
    /// la partie. Affichage seulement, jamais écrit.
    func displayName(_ item: InventoryItem) -> String {
        catalog?.entry(for: item)?.displayName ?? item.name
    }

    /// L'icône d'une case (B6-C3), découpée à la demande puis gardée par clé
    /// d'icône — la clé est calculée **avant** la découpe (revue finale) :
    /// un cache atteint ne redécoupe rien, la découpe n'a lieu qu'une fois
    /// par clé. `nil` sans catalogue, sans planches, ou si l'objet n'y
    /// figure pas (objet de mod, case hors planche, planche incohérente) —
    /// jamais d'erreur.
    /// Affichage seulement, jamais écrit.
    func icon(_ item: InventoryItem) -> CGImage? {
        guard let catalog, let iconSheets,
              let key = ItemIconSheets.iconKey(for: item, in: catalog) else { return nil }
        if let cached = iconCache[key] { return cached }
        guard let icon = iconSheets.icon(for: item, in: catalog), let image = icon.cgImage() else { return nil }
        iconCache[key] = image
        return image
    }

    /// L'empreinte que l'écriture doit retrouver : celle de la lecture, dès que le
    /// sac ou un coffre est modifié, sauf écrasement confirmé.
    func expectedStamp(overwriteNewer: Bool) -> SaveDocument.Stamp? {
        overwriteNewer || changedSlots + changedChestSlots == 0 ? nil : loaded?.stamp
    }

    /// Modifications non enregistrées : champs de la fiche, cases du sac et des coffres, étiquette et note.
    var changeCount: Int {
        let note = notes.note(for: save.folderName)
        return draft.changedFields(from: SaveFarmerDraft(save)) + changedSlots + changedChestSlots
            + (noteTag == note.tag ? 0 : 1) + (noteText == note.note ? 0 : 1)
    }

    /// Ce que l'écriture doit porter (`nil` = non modifié) ; la note de l'app s'enregistre à part.
    /// Les seules cases modifiées, avec leur lecture : même après un écrasement confirmé, une case
    /// que la partie plus récente a changée est refusée (`SaveDocument.applySlots`).
    /// `chests` : les seuls coffres modifiés, par `id`.
    func pendingEdits() -> (sheet: SaveFarmerSheet?, items: [SlotEdit]?, chests: [String: [SlotEdit]]?) {
        let sheet = draft.changedFields(from: SaveFarmerDraft(save)) > 0 ? draft.sheet(for: save) : nil
        let changed = chestChanges.filter { !$0.edits.isEmpty }
        let chests = changed.isEmpty ? nil : Dictionary(changed.map { ($0.id, $0.edits) }, uniquingKeysWith: { a, _ in a })
        return (sheet, bagChanges.isEmpty ? nil : bagChanges, chests)
    }

    private var bagChanges: [SlotEdit] {
        loaded.map { SlotEdit.changes(inventory, from: $0.inventory) } ?? []
    }

    private var changedSlots: Int { bagChanges.count }

    private var changedChestSlots: Int { chestChanges.reduce(0) { $0 + $1.edits.count } }

    /// Chaque coffre édité et ses cases modifiées, rapproché de sa lecture par `id`, jamais par position.
    private var chestChanges: [(id: String, edits: [SlotEdit])] {
        guard let loaded else { return [] }
        let read = Dictionary(loaded.chests.map { ($0.id, $0.items) }, uniquingKeysWith: { a, _ in a })
        return chests.compactMap { chest in
            read[chest.id].map { (chest.id, SlotEdit.changes(chest.items, from: $0)) }
        }
    }
}
