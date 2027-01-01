import Foundation

/// Le catalogue des objets du jeu installé (B4) : nom affiché dans la langue
/// du jeu, planche et case de l'icône, catégorie. Lu dans `Data/Objects` et
/// `Data/BigCraftables` ; un `DisplayName` `[LocalizedText Fichier:Clé]`
/// se résout par `Strings/<Fichier>.<suffixe>.xnb`, puis par le fichier de
/// base, puis par le `Name` interne. Les objets des packs Content Patcher
/// du dossier `Mods` s'y ajoutent ensuite, posés par la session **après**
/// le jeu (B6-D2b) — le jeu l'emporte sur un identifiant commun. Ne sert
/// qu'à l'affichage : jamais écrit dans une partie.
struct GameCatalog: Sendable {
    struct Entry: Codable, Equatable, Sendable {
        let id: String
        let displayName: String
        /// `nil` : la planche par défaut du jeu.
        let texture: String?
        let spriteIndex: Int
        let category: Int
        /// Taille dessinée d'un meuble ; `nil` pour les autres.
        var size: ItemSpriteRules.Size?
        /// Ce qu'il faut écrire pour créer l'objet (B6 plan 2) ; `nil` : jamais proposé à la création
        /// (familles, champ de mod illisible).
        var creation: Creation?
    }

    /// Les champs que le jeu pose en créant un objet (`Object(itemId, stack)`, `Object(tile, itemId)`
    /// de `StardewValley.Object`, décompilé 1.6.15) et ne recalcule **jamais** au chargement : un nœud
    /// sans `<price>` se vend 0, sans `<name>` s'appelle `Error Item`. Valeurs par défaut = celles de
    /// `ObjectData` / `BigCraftableData` (champ absent des données).
    struct Creation: Codable, Equatable, Sendable {
        /// `Name` interne ; l'identifiant s'il manque (`ItemRegistry…InternalName`).
        var name: String
        /// `Type` d'un objet (`Basic`, `Cooking`…) ; `Crafting` pour un gros objet ; `nil` : non écrit.
        var type: String?
        var price: Int = 0
        var edibility: Int = -300
        var fragility: Int = 0
        var canBePlacedOutdoors = false
        var canBePlacedIndoors = false
        var isLamp = false
    }

    let objects: [String: Entry]
    let bigCraftables: [String: Entry]
    /// Clé d'asset normalisée (`ContentPatcherObjects.assetKey`) → PNG qu'un
    /// pack `Load` (B6-D2). Vide pour le jeu seul.
    var modTextures: [String: URL] = [:]
    /// Armes, outils, chapeaux, bottes, chemises, pantalons, meubles : nom et icône, jamais écrits.
    var families: [ItemFamily: [String: Entry]] = [:]

    /// Catégorie que le jeu donne aux gros objets (`Object.BigCraftableCategory`).
    static let bigCraftableCategory = -9

    /// L'entrée d'une case : la table `BigCraftables` pour un gros objet (un
    /// Coffre `130` n'est pas le Thon), `Objects` pour un `xsi:type="Object"`,
    /// la table de sa famille pour le reste (armes, outils, chapeaux…), rien sans famille.
    func entry(for item: InventoryItem) -> Entry? {
        if item.isBigCraftable { return bigCraftables[Self.unqualified(item.itemId, "(BC)")] }
        if item.isObject { return objects[Self.unqualified(item.itemId, "(O)")] }
        guard let family = item.family else { return nil }
        if family == .objectSprite { return objects[Self.unqualified(item.itemId, "(O)")] }
        return families[family]?[Self.unqualified(item.itemId)]
    }

    private static func unqualified(_ id: String, _ prefix: String) -> String {
        id.hasPrefix(prefix) ? String(id.dropFirst(prefix.count)) : id
    }

    // MARK: - Chargement

    /// Lit le catalogue dans le dossier `Content` du jeu. `language` : le code
    /// de langue du jeu (`fr`, `de`, `en`…). Fichiers `Data` absents :
    /// `gameNotFound` ; illisibles : `unreadable`. Un fichier `Strings`
    /// manquant ou illisible ne fait que replier le nom.
    static func load(gameContent: URL, language: String) -> Result<GameCatalog, CatalogProblem> {
        func table(_ name: String, _ schema: XnbSchema) -> Result<XnbValue, CatalogProblem> {
            let url = gameContent.appendingPathComponent("Data/\(name).xnb")
            guard let data = FileManager.default.contents(atPath: url.path) else { return .failure(.gameNotFound) }
            do { return .success(try XnbTypedReader.read(data, root: schema)) }
            // Le nom du fichier seulement : la ligne s'affiche telle quelle à l'utilisateur.
            catch { return .failure(.unreadable("Data/\(name).xnb")) }
        }
        let objects: XnbValue, bigCraftables: XnbValue
        switch (table("Objects", .objects), table("BigCraftables", .bigCraftables)) {
        case (.success(let o), .success(let b)): (objects, bigCraftables) = (o, b)
        case (.failure(let problem), _), (_, .failure(let problem)): return .failure(problem)
        }
        var cache: [String: [String: String]?] = [:]
        let tables = loadFamilyTables(gameContent: gameContent, suffix: fileSuffix(languageCode: language))
        return .success(build(objects: objects, bigCraftables: bigCraftables, language: language, tables: tables) { asset in
            if let cached = cache[asset] { return cached }
            let url = gameContent.appendingPathComponent(asset + ".xnb")
            let strings = FileManager.default.contents(atPath: url.path).flatMap { data -> [String: String]? in
                do { return try XnbStringDictionaryReader.read(data) } catch { return nil } // repli sur la base
            }
            cache[asset] = strings
            return strings
        })
    }

    /// Le catalogue depuis les deux tables lues ; `strings` rend le
    /// dictionnaire d'un fichier `Strings` (`Strings/Objects.fr-FR`, sans
    /// extension), `nil` s'il manque.
    static func build(objects: XnbValue, bigCraftables: XnbValue, language: String,
                      tables: ItemFamilyTables = ItemFamilyTables(), strings: (String) -> [String: String]?) -> GameCatalog {
        let suffix = fileSuffix(languageCode: language)
        func resolve(_ displayName: String, name: String) -> String {
            guard let (file, key) = localizedTextReference(displayName) else { return displayName.isEmpty ? name : displayName }
            if let suffix, let text = strings("\(file).\(suffix)")?[key] { return text }
            return strings(file)?[key] ?? name
        }
        func entries(_ table: XnbValue, big: Bool) -> [String: Entry] {
            guard case .dictionary(let pairs) = table else { return [:] }
            var result: [String: Entry] = [:]
            for pair in pairs {
                guard case .string(let id) = pair.key, case .object(let fields) = pair.value else { continue }
                let name = fields["Name"]?.stringValue ?? id
                let texture = fields["Texture"]?.stringValue
                result[id] = Entry(id: id,
                                   displayName: resolve(fields["DisplayName"]?.stringValue ?? "", name: name),
                                   texture: texture?.isEmpty == false ? texture : nil,
                                   spriteIndex: fields["SpriteIndex"]?.intValue ?? 0,
                                   category: big ? bigCraftableCategory : fields["Category"]?.intValue ?? 0,
                                   creation: creation(fields, id: id, name: name, big: big))
            }
            return result
        }
        return GameCatalog(objects: entries(objects, big: false),
                           bigCraftables: entries(bigCraftables, big: true),
                           families: familyEntries(tables, resolve: { resolve($0, name: $1) }))
    }

    /// `[LocalizedText Strings\\Objects:Parsnip_Name]` → (`Strings/Objects`,
    /// `Parsnip_Name`). Arguments après la clé ignorés ; `nil` pour un texte
    /// littéral.
    static func localizedTextReference(_ text: String) -> (file: String, key: String)? {
        let prefix = "[LocalizedText "
        guard text.hasPrefix(prefix), text.hasSuffix("]") else { return nil }
        let body = text.dropFirst(prefix.count).dropLast()
        guard let reference = body.split(separator: " ").first,
              let colon = reference.firstIndex(of: ":") else { return nil }
        let file = reference[..<colon].replacingOccurrences(of: "\\", with: "/")
        let key = String(reference[reference.index(after: colon)...])
        return file.isEmpty || key.isEmpty ? nil : (file, key)
    }

    // MARK: - Langue et dossier du jeu

    /// Suffixe des fichiers traduits du jeu (`LocalizedContentManager`) ;
    /// `nil` : le fichier de base (`en`, langue de mod, code inconnu).
    static func fileSuffix(languageCode: String) -> String? {
        let suffixes = ["ja": "ja-JP", "ru": "ru-RU", "zh": "zh-CN", "pt": "pt-BR", "es": "es-ES",
                        "de": "de-DE", "th": "th-TH", "fr": "fr-FR", "ko": "ko-KR", "it": "it-IT",
                        "tr": "tr-TR", "hu": "hu-HU"]
        return suffixes[languageCode]
    }

    /// La langue du jeu : `<languageCode>` de `startup_preferences`, sinon
    /// celle de l'app (`fr` → fichiers `fr-FR`).
    static func gameLanguage(startupPreferences: Data?, appLanguage: String) -> String {
        guard let data = startupPreferences, let text = String(data: data, encoding: .utf8),
              let range = text.range(of: "<languageCode>\\s*([^<\\s]+)\\s*</languageCode>", options: .regularExpression)
        else { return appLanguage }
        let tag = text[range]
        return tag.replacingOccurrences(of: "</?languageCode>|\\s", with: "", options: .regularExpression)
    }

    /// Le dossier `Content` depuis `gameDir` (`<app>/Contents/MacOS`),
    /// ou depuis le `.app` lui-même ; `nil` s'il n'existe pas.
    static func contentFolder(gameDir: String) -> URL? {
        guard !gameDir.isEmpty else { return nil }
        let dir = URL(fileURLWithPath: gameDir)
        let candidates = [
            dir.deletingLastPathComponent().appendingPathComponent("Resources/Content"),
            dir.appendingPathComponent("Contents/Resources/Content"),
            dir.appendingPathComponent("Content"),
        ]
        return candidates.first { url in
            var isDirectory: ObjCBool = false
            return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) && isDirectory.boolValue
        }
    }

    /// Tout le chemin de l'app : dossier du jeu, langue, lecture — le
    /// catalogue du jeu **seul** ; les objets des mods s'y ajoutent après
    /// coup, posés par la session (B6-D2b) pour que les noms du jeu
    /// n'attendent pas le balayage du dossier `Mods`. La langue passe par
    /// `gameLanguage` — une seule lecture de `startup_preferences` (revue
    /// B6-D). Sans fil imposé — à appeler hors du fil principal.
    static func load(gameDir: String, appLanguage: String,
                     appDataFolder: URL = GameControlPreferences.appDataFolder) -> Result<GameCatalog, CatalogProblem> {
        guard let content = contentFolder(gameDir: gameDir) else { return .failure(.gameNotFound) }
        let language = gameLanguage(appLanguage: appLanguage, appDataFolder: appDataFolder)
        return load(gameContent: content, language: language)
    }

    /// Le dossier `Mods` du jeu (`<gameDir>/Mods`) ; `nil` si `gameDir` est
    /// vide. Les mods désactivés s'y trouvent aussi, en dossiers pointés
    /// (§4.1) — la lecture des packs les lit (B6-D2), une partie garde
    /// leurs objets.
    static func modsFolder(gameDir: String) -> URL? {
        guard !gameDir.isEmpty else { return nil }
        return URL(fileURLWithPath: gameDir).appendingPathComponent("Mods")
    }

    /// La langue du jeu, même règle que `load` (`startup_preferences`, sinon
    /// la langue de l'app) — pour l'appelant qui balaye les mods après le
    /// catalogue (B6-D2b) : l'i18n des packs se lit dans la langue de la
    /// partie, pas celle de l'app. Revue B6-D : plus de `gameDir`, que
    /// `load` n'utilisait pas.
    static func gameLanguage(appLanguage: String,
                             appDataFolder: URL = GameControlPreferences.appDataFolder) -> String {
        let prefs = FileManager.default.contents(atPath: appDataFolder.appendingPathComponent("startup_preferences").path)
        return gameLanguage(startupPreferences: prefs, appLanguage: appLanguage)
    }
}

/// Le catalogue complété par les mods (B6-D2).
extension GameCatalog {
    /// Les objets des packs Content Patcher rejoignent le catalogue : sur un
    /// identifiant commun, l'entrée du jeu reste ; les entrées de mods et
    /// leurs PNG s'ajoutent — la première définition gagne, l'ordre vient du
    /// balayage de `Mods`.
    func merging(_ mods: ContentPatcherObjects) -> GameCatalog {
        var objects = self.objects
        for (id, entry) in mods.objects where objects[id] == nil { objects[id] = entry }
        var bigCraftables = self.bigCraftables
        for (id, entry) in mods.bigCraftables where bigCraftables[id] == nil { bigCraftables[id] = entry }
        var modTextures = self.modTextures
        for (key, url) in mods.textures where modTextures[key] == nil { modTextures[key] = url }
        var families = self.families
        for (family, entries) in mods.families {
            for (id, entry) in entries where families[family]?[id] == nil { families[family, default: [:]][id] = entry }
        }
        return GameCatalog(objects: objects, bigCraftables: bigCraftables, modTextures: modTextures, families: families)
    }
}

/// Pourquoi le catalogue manque : affiché en une ligne au-dessus du sac.
enum CatalogProblem: Error, Equatable, Sendable {
    case gameNotFound
    case unreadable(String)
}

extension GameCatalog {
    /// Les champs de création d'une ligne de `Data/Objects` ou `Data/BigCraftables`.
    static func creation(_ fields: [String: XnbValue], id: String, name: String, big: Bool) -> Creation? {
        var tags: [String] = []
        if case .list(let values)? = fields["ContextTags"] { tags = values.compactMap(\.stringValue) }
        guard !needsDedicatedClass(id: id, type: fields["Type"]?.stringValue, tags: tags, big: big) else { return nil }
        var creation = Creation(name: name, type: big ? "Crafting" : fields["Type"]?.stringValue,
                                price: fields["Price"]?.intValue ?? 0)
        if big {
            creation.fragility = fields["Fragility"]?.intValue ?? 0
            creation.canBePlacedOutdoors = fields["CanBePlacedOutdoors"]?.boolValue ?? true
            creation.canBePlacedIndoors = fields["CanBePlacedIndoors"]?.boolValue ?? true
            creation.isLamp = fields["IsLamp"]?.boolValue ?? false
        } else {
            creation.edibility = fields["Edibility"]?.intValue ?? -300
        }
        return creation
    }

    /// Les objets que le jeu ne crée pas comme un `Object` simple (`ObjectDataDefinition` et
    /// `BigCraftableDataDefinition.CreateItem`, décompilés 1.6.15) : torche (`Torch`), anneau
    /// (`Ring`, `CombinedRing`), `812` (`ColoredObject`), `(BC)221` (`ItemPedestal`). Écrits en
    /// `xsi:type="Object"`, ils perdraient leur effet : jamais proposés à la création.
    static func needsDedicatedClass(id: String, type: String?, tags: [String], big: Bool) -> Bool {
        if big { return id == "221" }
        let lowered = Set(tags.map { $0.lowercased() })
        return ["801", "812", "880"].contains(id) || type?.lowercased() == "ring"
            || lowered.contains("torch_item") || lowered.contains("item_type_ring")
    }
}

private extension XnbValue {
    var boolValue: Bool? {
        if case .bool(let value) = self { return value }
        return nil
    }

    var stringValue: String? {
        if case .string(let value) = self { return value }
        return nil
    }

    var intValue: Int? {
        if case .int(let value) = self { return Int(value) }
        return nil
    }
}
