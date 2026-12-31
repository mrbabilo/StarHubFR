import Foundation

/// Les tables des familles hors objets, lues dans `Data` : quatre tables typées
/// (outils, armes, chemises, pantalons) et trois textes `a/b/c` (chapeaux, bottes,
/// meubles). Une table absente ou illisible reste `nil` : ses objets restent sans
/// icône, les autres familles ne s'en ressentent pas.
struct ItemFamilyTables: Sendable {
    var tools: XnbValue?
    var weapons: XnbValue?
    var shirts: XnbValue?
    var pants: XnbValue?
    var hats: [String: String]?
    var boots: [String: String]?
    var furniture: [String: String]?
}

extension GameCatalog {
    /// Les entrées de chaque famille. `resolve` : le nom affiché d'un `DisplayName`
    /// (`[LocalizedText …]` résolu, sinon le texte, sinon le `Name`).
    static func familyEntries(_ tables: ItemFamilyTables,
                              resolve: (_ displayName: String, _ name: String) -> String) -> [ItemFamily: [String: Entry]] {
        var families: [ItemFamily: [String: Entry]] = [:]
        families[.tool] = typed(tables.tools, resolve: resolve)
        families[.weapon] = typed(tables.weapons, resolve: resolve)
        families[.shirt] = typed(tables.shirts, resolve: resolve)
        families[.pants] = typed(tables.pants, resolve: resolve)
        families[.hat] = records(tables.hats, family: .hat, resolve: resolve)
        families[.boots] = records(tables.boots, family: .boots, resolve: resolve)
        families[.furniture] = records(tables.furniture, family: .furniture, resolve: resolve)
        return families.filter { !$0.value.isEmpty }
    }

    /// Une table typée : `Texture` vide = planche par défaut ; l'icône d'un outil suit
    /// `MenuSpriteIndex` quand il est écrit (≥ 0), sinon `SpriteIndex`.
    private static func typed(_ table: XnbValue?, resolve: (String, String) -> String) -> [String: Entry] {
        guard case .dictionary(let pairs)? = table else { return [:] }
        var result: [String: Entry] = [:]
        for pair in pairs {
            guard case .string(let id) = pair.key, case .object(let fields) = pair.value else { continue }
            let name = fields["Name"]?.stringText ?? id
            let menu = fields["MenuSpriteIndex"]?.intNumber ?? -1
            // Sans index lisible : pas d'entrée, donc pas d'icône fausse (case 0).
            guard let index = menu >= 0 ? menu : fields["SpriteIndex"]?.intNumber else { continue }
            let texture = fields["Texture"]?.stringText
            result[id] = Entry(id: id, displayName: resolve(fields["DisplayName"]?.stringText ?? "", name),
                               texture: texture?.isEmpty == false ? texture : nil, spriteIndex: index, category: 0)
        }
        return result
    }

    private static func records(_ table: [String: String]?, family: ItemFamily,
                                resolve: (String, String) -> String) -> [String: Entry] {
        var result: [String: Entry] = [:]
        for (id, text) in table ?? [:] {
            if let entry = record(id: id, text: text, family: family, resolve: resolve) { result[id] = entry }
        }
        return result
    }

    /// Un texte `a/b/c` de chapeau, botte ou meuble (`ItemSpriteRules.recordFields`) : nom en 0,
    /// nom affiché, index et planche. Index absent ou négatif : l'identifiant, s'il est numérique —
    /// sinon pas d'entrée, donc pas d'icône fausse. Sert au jeu et aux packs Content Patcher.
    static func record(id: String, text: String, family: ItemFamily,
                       resolve: (_ displayName: String, _ name: String) -> String) -> Entry? {
        guard let layout = ItemSpriteRules.recordFields(family) else { return nil }
        let fields = text.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        func field(_ index: Int) -> String { index < fields.count ? fields[index] : "" }
        let written = Int(field(layout.sprite))
        guard let index = written.flatMap({ $0 >= 0 ? $0 : nil }) ?? Int(id) else { return nil }
        let name = field(0).isEmpty ? id : field(0)
        let texture = field(layout.texture)
        let size = family == .furniture ? ItemSpriteRules.furnitureSize(type: field(1), tilesheetSize: field(2)) : nil
        return Entry(id: id, displayName: resolve(field(layout.name), name),
                     texture: texture.isEmpty ? nil : texture, spriteIndex: index, category: 0, size: size)
    }

    /// La famille d'une case lue hors `Object` : identifiant sans préfixe `(W)`, `(T)`…
    static func unqualified(_ id: String) -> String {
        guard id.hasPrefix("("), let close = id.firstIndex(of: ")") else { return id }
        return String(id[id.index(after: close)...])
    }

    /// Lit les sept tables ; `suffix` : le fichier traduit des textes (`hats.fr-FR`), s'il existe.
    static func loadFamilyTables(gameContent: URL, suffix: String?) -> ItemFamilyTables {
        func typedTable(_ name: String, _ schema: XnbSchema) -> XnbValue? {
            guard let data = FileManager.default.contents(atPath: gameContent.appendingPathComponent("Data/\(name).xnb").path)
            else { return nil }
            do { return try XnbTypedReader.read(data, root: schema) } catch { return nil }
        }
        func textTable(_ name: String) -> [String: String]? {
            for file in [suffix.map { "\(name).\($0)" }, name].compactMap({ $0 }) {
                guard let data = FileManager.default.contents(atPath: gameContent.appendingPathComponent("Data/\(file).xnb").path)
                else { continue }
                do { return try XnbStringDictionaryReader.read(data) } catch { continue }
            }
            return nil
        }
        return ItemFamilyTables(tools: typedTable("Tools", .tools), weapons: typedTable("Weapons", .weapons),
                                shirts: typedTable("Shirts", .shirts), pants: typedTable("Pants", .pants),
                                hats: textTable("hats"), boots: textTable("Boots"), furniture: textTable("Furniture"))
    }
}

private extension XnbValue {
    var stringText: String? {
        if case .string(let value) = self { return value }
        return nil
    }

    var intNumber: Int? {
        if case .int(let value) = self { return Int(value) }
        return nil
    }
}
