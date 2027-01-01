import Foundation

/// B6 plan 2 — ce qu'il faut écrire pour créer un objet d'un pack. Fichier à part :
/// `ContentPatcherObjects.swift` est au plafond du cliquet de taille.
extension ContentPatcherObjects {
    /// Les champs de création (`GameCatalog.Creation`) d'une entrée `EditData` ; un champ présent
    /// mais illisible (jeton non résolu, texte pour un nombre) rend `nil` : l'objet n'est pas proposé
    /// à la création plutôt qu'écrit faux. Absent : la valeur par défaut des données du jeu.
    static func creation(id: String, fields: [String: Any], big: Bool,
                         tokens: [String: String]) -> GameCatalog.Creation? {
        func text(_ key: String) -> String?? {
            guard let raw = ContentPatcherPacks.field(fields, key) else { return .some(nil) }
            guard let string = raw as? String else { return nil }
            let value = ContentPatcherTokens.substitute(string, tokens)
            return value.resolved ? .some(value.text) : nil
        }
        func number(_ key: String, _ fallback: Int) -> Int? {
            guard let raw = ContentPatcherPacks.field(fields, key) else { return fallback }
            guard let string = raw as? String else { return integer(raw) }
            let value = ContentPatcherTokens.substitute(string, tokens)
            return value.resolved ? integer(value.text) : nil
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
        let tags = (ContentPatcherPacks.field(fields, "ContextTags") as? [Any])?.compactMap { $0 as? String } ?? []
        guard !GameCatalog.needsDedicatedClass(id: id, type: type, tags: tags, big: big) else { return nil }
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

    /// Un nombre JSON, ou un texte qui en contient un.
    private static func integer(_ value: Any?) -> Int? {
        if let n = value as? Int { return n }
        if let s = value as? String { return Int(s.trimmingCharacters(in: .whitespaces)) }
        return nil
    }
}
