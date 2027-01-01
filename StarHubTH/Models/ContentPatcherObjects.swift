import Foundation

/// Les objets ajoutés par les packs Content Patcher (B6-D1) : entrées de
/// catalogue (`EditData` de `Data/Objects` et `Data/BigCraftables`) et PNG
/// que les packs `Load` — de quoi donner icône et nom aux objets de mods
/// comme au jeu. Lecture **statique**, jetons simples seulement (mesure D0
/// 2026-12-25) : `When`, jetons dynamiques et à argument hors périmètre ;
/// ce qui ne se résout pas est ignoré, l'objet garde l'icône générique.
/// Type pur : rien n'est écrit, ni dans un mod ni dans une partie.
struct ContentPatcherObjects: Codable, Sendable, Equatable {
    /// Identifiant → entrée ; `texture` : l'asset tel qu'écrit, `\`→`/`.
    var objects: [String: GameCatalog.Entry] = [:]
    /// Identifiant → entrée, catégorie fixée à `GameCatalog.bigCraftableCategory`.
    var bigCraftables: [String: GameCatalog.Entry] = [:]
    /// Clé d'asset normalisée (`assetKey`) → PNG existant dans le pack.
    var textures: [String: URL] = [:]
    /// Chapeaux, bottes, meubles des packs (`EditData` de `Data/hats`, `Data/Boots`, `Data/Furniture`).
    var families: [ItemFamily: [String: GameCatalog.Entry]] = [:]

    /// Clé d'asset : `\`→`/`, espaces de bord retirées, minuscules.
    static func assetKey(_ name: String) -> String {
        name.replacingOccurrences(of: "\\", with: "/")
            .trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    /// Confinement (revue B6-D) : `path` désigne-t-il un enfant de `root` ?
    /// La barre finale de la racine est tolérée, la racine elle-même n'est
    /// pas « dedans », et `/a/bc` n'est pas dans `/a/b`. C'est le contrôle
    /// de `readPack`, extrait pour se tester à part.
    static func isInside(_ path: String, root: String) -> Bool {
        let base = root.hasSuffix("/") ? String(root.dropLast()) : root
        return path.hasPrefix(base + "/")
    }

    /// Aucun objet, aucun gros objet, aucune texture — rien à fusionner.
    var isEmpty: Bool { families.isEmpty && objects.isEmpty && bigCraftables.isEmpty && textures.isEmpty }

    /// Lit un pack (dossier avec `content.json` à sa racine) : `Include`
    /// suivi (5 niveaux), `Load` de PNG, `EditData` des deux tables. Comme
    /// Content Patcher, la **dernière** définition d'un identifiant ou d'un
    /// asset gagne dans le pack (`Include` compris, dans l'ordre de lecture)
    /// ; entre packs, `absorb` garde la première (revue B6-D). Manquant ou
    /// non résolu : ignoré, sans erreur. Sans fil imposé — à appeler hors
    /// du fil principal, comme le catalogue.
    static func readPack(at folder: URL, modId: String, language: String) -> ContentPatcherObjects {
        readPackTracked(at: folder, modId: modId, language: language).objects
    }

    /// `readPack`, plus les fichiers `Include` visés (chemins relatifs au pack, présents ou
    /// non) : la mémoire de `cachedRead` surveille leur date.
    static func readPackTracked(at folder: URL, modId: String, language: String)
        -> (objects: ContentPatcherObjects, included: [String]) {
        let reader = PackReader(folder: folder, modId: modId, language: language)
        return (reader.read(), reader.included)
    }

    /// N'ajoute que les clés absentes : la première définition gagne (l'ordre du dossier `Mods` est réglé par B6-D2).
    mutating func absorb(_ other: ContentPatcherObjects) {
        for (id, entry) in other.objects where objects[id] == nil { objects[id] = entry }
        for (id, entry) in other.bigCraftables where bigCraftables[id] == nil { bigCraftables[id] = entry }
        for (key, url) in other.textures where textures[key] == nil { textures[key] = url }
        for (family, entries) in other.families {
            for (id, entry) in entries where families[family]?[id] == nil { families[family, default: [:]][id] = entry }
        }
    }
}

/// B6-D2 (suites 2) — les packs Content Patcher lus depuis la liste de mods
/// de l'app : un seul parcours du dossier `Mods`, celui du scanner — plus de
/// second balayage dédié. Racines actives d'abord, désactivées ensuite
/// (§4.1 — une partie garde les objets d'un mod désactivé), à `folderName`
/// croissant dans chaque groupe ; la première définition d'un identifiant
/// ou d'un asset gagne (`absorb`). Liste vide, racine ou dossier `Mods`
/// illisible : résultat vide, sans erreur. Sans fil imposé — comme le
/// catalogue, à appeler hors du fil principal.
extension ContentPatcherObjects {
    /// `pack` : la lecture d'un dossier de pack (par défaut `readPack(_:in:language:)`) ; la
    /// mémoire de `cachedRead` y substitue sa copie d'un pack inchangé.
    static func read(mods: [ModItem], modsRoot: String, language: String,
                     pack: ((ContentPatcherPacks.PackDirectory, ModItem) -> ContentPatcherObjects)? = nil) -> ContentPatcherObjects {
        var result = ContentPatcherObjects()
        for root in packRoots(mods) {
            for dir in ContentPatcherPacks.packDirectories(of: root, modsRoot: modsRoot) {
                result.absorb(pack?(dir, root) ?? readPack(dir, in: root, language: language))
            }
        }
        return result
    }

    /// Un dossier de pack : vide s'il n'est pas un pack Content Patcher (`modId`).
    static func readPack(_ dir: ContentPatcherPacks.PackDirectory, in root: ModItem, language: String) -> ContentPatcherObjects {
        readPackTracked(dir, in: root, language: language).objects
    }

    static func readPackTracked(_ dir: ContentPatcherPacks.PackDirectory, in root: ModItem, language: String)
        -> (objects: ContentPatcherObjects, included: [String]) {
        guard let modId = modId(of: dir, in: root) else { return (ContentPatcherObjects(), []) }
        return readPackTracked(at: URL(fileURLWithPath: dir.path), modId: modId, language: language)
    }

    /// Les racines de la liste dans l'ordre de lecture : pas les composants
    /// (§4.10 — un composant vit sous sa racine, ses packs se lisent par
    /// elle), actives d'abord, puis `folderName` croissant. `read` et la
    /// signature de `cachedRead` suivent le même ordre — même liste, même
    /// énumération de packs.
    static func packRoots(_ mods: [ModItem]) -> [ModItem] {
        mods.filter { !$0.isPackComponent }.sorted { a, b in
            if a.isEnabled != b.isEnabled { return a.isEnabled }
            return a.folderName < b.folderName
        }
    }

    /// Le modId d'un dossier de pack : le `UniqueID` du `ModItem` qui le
    /// porte (racine ou composant — c'est le jeton `{{ModId}}` de ses
    /// patches), pourvu que son manifeste déclare bien un pack Content
    /// Patcher (le contrôle du balayage d'origine, BOM retiré par
    /// `PackFile.json`). Les autres — Json Assets, manifeste absent,
    /// en-tête de groupe sans identifiant — sont ignorés.
    private static func modId(of dir: ContentPatcherPacks.PackDirectory, in root: ModItem) -> String? {
        guard let manifest = PackFile.json(URL(fileURLWithPath: dir.path + "/manifest.json")),
              hostsContentPatcher(manifest) else { return nil }
        let modItem = root.components.first { $0.folderName == dir.folderName } ?? root
        return modItem.uniqueId.isEmpty ? nil : modItem.uniqueId
    }

    /// `ContentPackFor.UniqueID` vaut `Pathoschild.ContentPatcher` (sans casse).
    private static func hostsContentPatcher(_ manifest: [String: Any]) -> Bool {
        guard let host = ContentPatcherPacks.field(manifest, "ContentPackFor") as? [String: Any],
              let id = ContentPatcherPacks.field(host, "UniqueID") as? String else { return false }
        return id.trimmingCharacters(in: .whitespacesAndNewlines)
            .caseInsensitiveCompare("Pathoschild.ContentPatcher") == .orderedSame
    }
}

/// Lecteur d'un pack : `Changes` parcourues (inclusions comprises), jetons
/// remplacés, entrées et PNG rangés. Les clés JSON sont lues sans casse par
/// `ContentPatcherPacks.field` (le parc écrit `action` en minuscules) ; le
/// texte par `ManifestJSON.decode`, conscient des chaînes — il ne confond
/// pas le `//****` de SVE avec un commentaire bloc (mesure D0).
private final class PackReader {
    private let root: URL
    private let modId: String
    private let language: String
    /// `ModId` + options de config, noms en minuscules.
    private var tokens: [String: String] = [:]
    private var i18n: [String: String] = [:]
    private var result = ContentPatcherObjects()
    /// Les fichiers `Include` visés, relatifs au pack, dans l'ordre de lecture.
    private(set) var included: [String] = []

    init(folder: URL, modId: String, language: String) {
        self.root = folder.resolvingSymlinksInPath().standardized
        self.modId = modId
        self.language = language
    }

    func read() -> ContentPatcherObjects {
        guard let content = PackFile.json(root.appendingPathComponent("content.json")) else { return result }
        readConfig(content)
        readI18n()
        walk(ContentPatcherPacks.field(content, "Changes") as? [Any] ?? [], depth: 0)
        return result
    }

    // MARK: Config et i18n

    /// Options de config : `ConfigSchema.<clé>.Default` (premier élément
    /// d'une liste à virgules), remplacé par `config.json` du pack.
    private func readConfig(_ content: [String: Any]) {
        tokens = ["modid": modId]
        if let schema = ContentPatcherPacks.field(content, "ConfigSchema") as? [String: Any] {
            for (key, option) in schema {
                guard let def = ContentPatcherPacks.field(option as? [String: Any] ?? [:], "Default") else { continue }
                tokens[key.lowercased()] = Self.firstChoice(def)
            }
        }
        if let config = PackFile.json(root.appendingPathComponent("config.json")) {
            for (key, value) in config { tokens[key.lowercased()] = Self.text(value) }
        }
    }

    /// `default.json` d'abord : la langue du jeu, lue ensuite, l'emporte.
    private func readI18n() {
        for name in ["default", language] {
            guard let pairs = PackFile.json(root.appendingPathComponent("i18n/\(name).json")) else { continue }
            for (key, text) in pairs.compactMapValues({ $0 as? String }) where !text.isEmpty { i18n[key] = text }
        }
    }

    // MARK: Patches

    private func walk(_ changes: [Any], depth: Int) {
        for change in changes {
            guard let patch = change as? [String: Any],
                  let action = ContentPatcherPacks.field(patch, "Action") as? String else { continue }
            switch action.lowercased() {
            case "include":
                include(ContentPatcherPacks.field(patch, "FromFile") as? String ?? "", depth)
            case "load": load(patch)
            case "editdata": editData(patch)
            default: break
            }
        }
    }

    /// `FromFile` : liste à virgules, chemins depuis la racine du pack
    /// (jamais du fichier qui inclut), suivis jusqu'à 5 niveaux.
    private func include(_ fromFile: String, _ depth: Int) {
        guard depth < ContentPatcherPacks.maxIncludeDepth else { return }
        for raw in fromFile.split(separator: ",") {
            let path = Tokens.substitute(raw.trimmingCharacters(in: .whitespaces), tokens).text
            guard let url = fileInPack(path) else { continue }
            included.append(String(url.path.dropFirst(root.path.count + 1)))
            guard let json = PackFile.json(url),
                  let changes = ContentPatcherPacks.field(json, "Changes") as? [Any] else { continue }
            walk(changes, depth: depth + 1)
        }
    }

    /// `Target` : liste à virgules ; pour chaque cible, `FromFile` résolu
    /// avec les jetons de cette cible. Retenu si `.png` (sans casse), sans
    /// jeton restant, fichier présent dans le pack — et la dernière
    /// définition de l'asset gagne dans le pack (revue B6-D).
    private func load(_ patch: [String: Any]) {
        guard let targets = ContentPatcherPacks.field(patch, "Target") as? String,
              let fromFile = (ContentPatcherPacks.field(patch, "FromFile") as? String)?
                  .trimmingCharacters(in: .whitespaces) else { return }
        for raw in targets.split(separator: ",") {
            let target = Tokens.substitute(raw.trimmingCharacters(in: .whitespaces), tokens)
            guard target.resolved, !target.text.isEmpty else { continue }
            var values = tokens
            for (name, value) in Tokens.targetTokens(target.text) { values[name] = value }
            let file = Tokens.substitute(fromFile, values)
            guard file.resolved, file.text.lowercased().hasSuffix(".png"),
                  let url = fileInPack(file.text), Self.isRegularFile(url) else { continue }
            result.textures[ContentPatcherObjects.assetKey(target.text)] = url
        }
    }

    /// `Entries` de `Data/Objects` ou `Data/BigCraftables` : identifiant ou
    /// `Texture` avec jeton restant → entrée ignorée ; une entrée `{}`
    /// (objet vide, pas `null`) reste une entrée de repli — nom =
    /// identifiant, planche par défaut, case 0 (revue B6-D) ; `SpriteIndex`
    /// entier ou texte d'entier (absent → 0, comme la mesure D0 et le
    /// catalogue du jeu) ; `Texture` absente → nil (planche par défaut).
    /// La **dernière** définition d'un identifiant gagne dans le pack
    /// (revue B6-D), `Include` compris.
    private func editData(_ patch: [String: Any]) {
        guard let targets = ContentPatcherPacks.field(patch, "Target") as? String,
              let entries = ContentPatcherPacks.field(patch, "Entries") as? [String: Any] else { return }
        for raw in targets.split(separator: ",") {
            let target = Tokens.substitute(raw.trimmingCharacters(in: .whitespaces), tokens)
            guard target.resolved else { continue }
            if let family = Self.textFamily(of: target.text) {
                textEntries(entries, family: family)
                continue
            }
            guard let big = Self.table(of: target.text) else { continue }
            for (rawId, rawFields) in entries {
                let id = Tokens.substitute(rawId, tokens)
                guard id.resolved, !id.text.isEmpty,
                      let fields = rawFields as? [String: Any],
                      let entry = makeEntry(id: id.text, fields: fields, big: big) else { continue }
                if big {
                    result.bigCraftables[id.text] = entry
                } else {
                    result.objects[id.text] = entry
                }
            }
        }
    }

    /// Les textes `a/b/c` d'une famille : identifiant, planche ou index avec jeton restant → entrée
    /// ignorée ; nom affiché `{{i18n:clé}}` résolu par le pack, sinon littéral, sinon le nom interne.
    private func textEntries(_ entries: [String: Any], family: ItemFamily) {
        guard let layout = ItemSpriteRules.recordFields(family) else { return }
        for (rawId, rawText) in entries {
            let id = Tokens.substitute(rawId, tokens)
            guard id.resolved, !id.text.isEmpty, let text = rawText as? String else { continue }
            var fields = text.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
            var usable = true
            for index in fields.indices {
                if index == layout.name, let key = Tokens.i18nKey(fields[index]) {
                    fields[index] = i18n[key] ?? ""
                    continue
                }
                let value = Tokens.substitute(fields[index], tokens)
                if value.resolved {
                    fields[index] = value.text
                } else if index == layout.name {
                    fields[index] = ""
                } else if index == layout.sprite || index == layout.texture {
                    usable = false
                }
            }
            guard usable, let entry = GameCatalog.record(id: id.text, text: fields.joined(separator: "/"), family: family,
                                                         resolve: { display, name in display.isEmpty ? name : display })
            else { continue }
            result.families[family, default: [:]][id.text] = entry
        }
    }

    /// La famille d'une cible à textes `a/b/c`, nil pour une autre.
    private static func textFamily(of target: String) -> ItemFamily? {
        switch ContentPatcherObjects.assetKey(target) {
        case "data/hats": return .hat
        case "data/boots": return .boots
        case "data/furniture": return .furniture
        default: return nil
        }
    }

    /// `true` : `Data/BigCraftables` ; `false` : `Data/Objects` ; nil : autre.
    private static func table(of target: String) -> Bool? {
        switch ContentPatcherObjects.assetKey(target) {
        case "data/objects": return false
        case "data/bigcraftables": return true
        default: return nil
        }
    }

    private func makeEntry(id: String, fields: [String: Any], big: Bool) -> GameCatalog.Entry? {
        var texture: String?
        if let raw = ContentPatcherPacks.field(fields, "Texture") as? String {
            let value = Tokens.substitute(raw, tokens)
            guard value.resolved else { return nil }
            texture = value.text.isEmpty ? nil : value.text.replacingOccurrences(of: "\\", with: "/")
        }
        var spriteIndex = 0
        if let raw = ContentPatcherPacks.field(fields, "SpriteIndex") {
            guard let index = Self.int(raw) else { return nil }
            spriteIndex = index
        }
        return GameCatalog.Entry(id: id, displayName: displayName(id: id, fields: fields), texture: texture,
                                 spriteIndex: spriteIndex,
                                 category: big ? GameCatalog.bigCraftableCategory
                                               : (Self.int(ContentPatcherPacks.field(fields, "Category")) ?? 0),
                                 creation: creation(id: id, fields: fields, big: big))
    }

    /// Les champs de création (`GameCatalog.Creation`) d'une entrée `EditData` ; un champ présent
    /// mais illisible (jeton non résolu, texte pour un nombre) rend `nil` : l'objet n'est pas proposé
    /// à la création plutôt qu'écrit faux. Absent : la valeur par défaut des données du jeu.
    private func creation(id: String, fields: [String: Any], big: Bool) -> GameCatalog.Creation? {
        func text(_ key: String) -> String?? {
            guard let raw = ContentPatcherPacks.field(fields, key) else { return .some(nil) }
            guard let string = raw as? String else { return nil }
            let value = Tokens.substitute(string, tokens)
            return value.resolved ? .some(value.text) : nil
        }
        func number(_ key: String, _ fallback: Int) -> Int? {
            guard let raw = ContentPatcherPacks.field(fields, key) else { return fallback }
            guard let string = raw as? String else { return Self.int(raw) }
            let value = Tokens.substitute(string, tokens)
            return value.resolved ? Self.int(value.text) : nil
        }
        func flag(_ key: String, _ fallback: Bool) -> Bool? {
            guard let raw = ContentPatcherPacks.field(fields, key) else { return fallback }
            if let value = raw as? Bool { return value }
            switch (raw as? String)?.trimmingCharacters(in: .whitespaces).lowercased() {
            case "true": return true
            case "false": return false
            default: return nil
            }
        }
        guard let name = text("Name"), let type = text("Type"), let price = number("Price", 0) else { return nil }
        var creation = GameCatalog.Creation(name: (name?.isEmpty == false ? name : nil) ?? id,
                                            type: big ? "Crafting" : type, price: price)
        if big {
            guard let fragility = number("Fragility", 0), let outdoors = flag("CanBePlacedOutdoors", true),
                  let indoors = flag("CanBePlacedIndoors", true), let lamp = flag("IsLamp", false) else { return nil }
            creation.fragility = fragility
            creation.canBePlacedOutdoors = outdoors
            creation.canBePlacedIndoors = indoors
            creation.isLamp = lamp
        } else {
            guard let edibility = number("Edibility", -300) else { return nil }
            creation.edibility = edibility
        }
        return creation
    }

    /// `{{i18n:clé}}` (langue puis default) ; sinon littéral sans jeton ;
    /// sinon `Name` ; sinon l'identifiant.
    private func displayName(id: String, fields: [String: Any]) -> String {
        if let raw = ContentPatcherPacks.field(fields, "DisplayName") as? String, !raw.isEmpty {
            if let key = Tokens.i18nKey(raw), let text = i18n[key] { return text }
            // Sans jeton du tout : substituer à vide résout.
            if Tokens.substitute(raw, [:]).resolved { return raw }
        }
        if let name = ContentPatcherPacks.field(fields, "Name") as? String, !name.isEmpty { return name }
        return id
    }

    // MARK: Fichiers et scalaires

    /// Le fichier d'un chemin relatif s'il reste dans le pack — `..` et
    /// symlink résolus (§4.9), jamais un chemin absolu ; nil sinon. La
    /// résolution et la racine passent par la même normalisation, et la
    /// barre finale éventuelle de la racine est tolérée (`isInside`, revue
    /// D1 puis B6-D).
    private func fileInPack(_ path: String) -> URL? {
        guard !path.isEmpty, !path.hasPrefix("/") else { return nil }
        let url = root.appendingPathComponent(path).resolvingSymlinksInPath().standardized
        return ContentPatcherObjects.isInside(url.path, root: root.path) ? url : nil
    }

    private static func isRegularFile(_ url: URL) -> Bool {
        var isDirectory: ObjCBool = false
        return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) && !isDirectory.boolValue
    }

    /// Entier ou texte d'entier (`"3"`), sinon nil.
    private static func int(_ value: Any?) -> Int? {
        if let n = value as? Int { return n }
        if let s = value as? String { return Int(s.trimmingCharacters(in: .whitespaces)) }
        return nil
    }

    /// La valeur d'un `Default` : premier élément d'une liste à virgules.
    private static func firstChoice(_ value: Any) -> String {
        if let list = value as? [Any], let first = list.first { return text(first) }
        return text(value).split(separator: ",", maxSplits: 1).first?
            .trimmingCharacters(in: .whitespaces) ?? ""
    }

    /// Un scalaire en texte (les listes, virgule-jointes, comme CP les
    /// rend). Booléen et nombre se départagent par le type CF (revue
    /// B6-D) : le pont `NSNumber` → `Bool` dirait `true` pour un `1`
    /// numérique — seul `CFGetTypeID` rend la distinction fiable.
    private static func text(_ value: Any) -> String {
        if let s = value as? String { return s }
        if let list = value as? [Any] { return list.map(text).joined(separator: ",") }
        if let number = value as? NSNumber {
            if CFGetTypeID(number) == CFBooleanGetTypeID() { return number.boolValue ? "true" : "false" }
            return number.stringValue
        }
        return ""
    }
}

private typealias Tokens = ContentPatcherTokens
