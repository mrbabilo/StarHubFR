import Foundation

/// B6-D2b (suites 2) — `cachedRead` : le cache des objets et icônes de **tous** les
/// packs Content Patcher, un pack par dossier, que les parties lisent. Le parc réel prend
/// ~1 min à lire en entier ; ensuite seul un pack dont la version ou les fichiers ont bougé
/// est relu (`ModPackStamp`). Changer de langue relit, c'est voulu.
/// `disk` : le même cache gardé d'un lancement à l'autre (`ModObjectsDiskCache`) ;
/// `nil` (tests) : mémoire du processus seulement, rien d'écrit.
/// Sûr depuis n'importe quel fil (il court dans la tâche détachée de
/// `SaveEditSession.loadCatalog`) : signature, lecture et pose passent par
/// le verrou — deux appels simultanés de la même liste n'en font qu'un.
/// Sans fil imposé.
extension ContentPatcherObjects {
    static func cachedRead(mods: [ModItem], modsRoot: String, language: String,
                           disk: ModObjectsDiskCache? = nil) -> ContentPatcherObjects {
        modObjectsMemory.value(mods: mods, modsRoot: modsRoot, language: language, disk: disk)
    }
}

/// L'état d'un dossier de pack qui dit si sa lecture gardée vaut encore : version du lecteur,
/// langue, version du mod (manifeste), état de sa racine (le toggle §4.1 renomme le dossier),
/// et dates de `manifest.json`, `content.json` (qu'une mise à jour réécrit), `config.json`
/// (jetons), des deux `i18n` lus (noms affichés, que le hub de traduction réécrit) et de
/// chaque fichier `Include` visé à la lecture. Les PNG ne comptent pas ici : ils ne changent
/// pas les entrées, et le cache des icônes surveille leur date (`ItemIconMemory`).
struct ModPackStamp: Codable, Equatable, Sendable {
    /// À monter dès que `ContentPatcherObjects.readPack` lit autre chose ou autrement :
    /// les packs gardés d'une version antérieure ne valent plus rien.
    static let readerVersion = 3

    var reader = Self.readerVersion
    let language: String
    let version: String
    let enabled: Bool
    let modified: [Date]

    static func of(_ dir: ContentPatcherPacks.PackDirectory, in root: ModItem, language: String,
                   included: [String]) -> ModPackStamp {
        let files = ["manifest.json", "content.json", "config.json", "i18n/default.json", "i18n/\(language).json"] + included
        return ModPackStamp(language: language, version: owner(of: dir, in: root).version,
                            enabled: root.isEnabled, modified: files.map { modified(of: dir.path + "/" + $0) })
    }

    /// Le mod qui porte le dossier : le composant du même `folderName`, sinon la racine
    /// (même règle que le `modId` de la lecture).
    private static func owner(of dir: ContentPatcherPacks.PackDirectory, in root: ModItem) -> ModItem {
        root.components.first { $0.folderName == dir.folderName } ?? root
    }

    /// La date de modification d'un fichier, `.distantPast` s'il manque ou si elle échappe.
    private static func modified(of path: String) -> Date {
        do {
            return try FileManager.default.attributesOfItem(atPath: path)[.modificationDate] as? Date ?? .distantPast
        } catch { return .distantPast }
    }
}

/// Une lecture de pack gardée et l'état du dossier au moment de la lire.
struct ModPackEntry: Codable, Equatable, Sendable {
    let stamp: ModPackStamp
    let objects: ContentPatcherObjects
    /// Les fichiers `Include` visés à cette lecture, relatifs au pack (dates dans `stamp`).
    var included: [String] = []
}

/// La mémoire de `cachedRead` : **un pack par dossier** (`<dossier Mods>|<folderName>`),
/// relu seulement si son état a bougé — une mise à jour de mod ne relit que ce mod. Le
/// résultat se rassemble à chaque appel dans l'ordre de `read` (actifs d'abord) : la
/// priorité entre packs reste juste. Les packs absents de la dernière liste sont oubliés.
/// `@unchecked Sendable` : l'état vivant ne sort jamais du verrou (AGENTS.md §4.6).
private final class ModObjectsMemory: @unchecked Sendable {
    private let lock = NSLock()
    private var packs: [String: ModPackEntry] = [:]
    /// Les fichiers disque déjà repris dans `packs` (un par emplacement).
    private var diskLoaded: Set<URL> = []

    func value(mods: [ModItem], modsRoot: String, language: String, disk: ModObjectsDiskCache?) -> ContentPatcherObjects {
        // Liste vide (scan de l'app pas encore fini, dossier `Mods`
        // illisible) : rien à lire — et rien à oublier, la mémoire ne se
        // vide pas sur ce vide (revue B6-D suites 2).
        guard !mods.isEmpty else { return ContentPatcherObjects() }
        lock.lock()
        defer { lock.unlock() }
        if let disk, !diskLoaded.contains(disk.file) {
            diskLoaded.insert(disk.file)
            for (key, entry) in disk.load() where packs[key] == nil { packs[key] = entry }
        }
        var seen = Set<String>()
        var changed = false
        let prefix = modsRoot + "|"
        let result = ContentPatcherObjects.read(mods: mods, modsRoot: modsRoot, language: language) { dir, root in
            let key = prefix + dir.folderName
            seen.insert(key)
            if let kept = self.packs[key],
               kept.stamp == ModPackStamp.of(dir, in: root, language: language, included: kept.included) {
                return kept.objects
            }
            let read = ContentPatcherObjects.readPackTracked(dir, in: root, language: language)
            let stamp = ModPackStamp.of(dir, in: root, language: language, included: read.included)
            self.packs[key] = ModPackEntry(stamp: stamp, objects: read.objects, included: read.included)
            changed = true
            return read.objects
        }
        // Un seul parc gardé : un pack retiré, ou l'ancien dossier `Mods` d'un jeu déplacé, s'oublie.
        let gone = packs.keys.filter { !seen.contains($0) }
        for key in gone { packs[key] = nil }
        if let disk, changed || !gone.isEmpty { disk.store(packs) }
        return result
    }
}

/// La mémoire du processus, posée une fois — `let` immuable, l'état vivant
/// est sous le verrou de la classe.
private let modObjectsMemory = ModObjectsMemory()
