import Foundation

/// Les filtres du sélecteur d'objets neufs (B6) : les catégories du jeu
/// (`Object.category`, négatives) regroupées en familles lisibles. Ne sert qu'à
/// filtrer l'affichage : la catégorie réellement écrite reste celle du catalogue.
enum ItemPickerCategory: CaseIterable, Sendable {
    case all, crops, fish, animals, artisan, minerals, resources, cooking, seedsAndTrees
    case decoration, bigCraftables, mods, other

    /// La famille d'une entrée du catalogue. Un objet de mod se range d'abord sous « Mods »,
    /// un gros objet sous « Gros objets » ; une catégorie inconnue ou nulle sous « Autres ».
    static func category(of entry: GameCatalog.Entry, isBigCraftable: Bool, isMod: Bool) -> ItemPickerCategory {
        if isMod { return .mods }
        if isBigCraftable { return .bigCraftables }
        return byGameCategory[entry.category] ?? .other
    }

    /// La clé de `assets/{en,fr}.json` du libellé du filtre.
    var localizedKey: String {
        switch self {
        case .all: return "saves_picker_category_all"
        case .crops: return "saves_picker_category_crops"
        case .fish: return "saves_picker_category_fish"
        case .animals: return "saves_picker_category_animals"
        case .artisan: return "saves_picker_category_artisan"
        case .minerals: return "saves_picker_category_minerals"
        case .resources: return "saves_picker_category_resources"
        case .cooking: return "saves_picker_category_cooking"
        case .seedsAndTrees: return "saves_picker_category_seeds"
        case .decoration: return "saves_picker_category_decoration"
        case .bigCraftables: return "saves_picker_category_big_craftables"
        case .mods: return "saves_picker_category_mods"
        case .other: return "saves_picker_category_other"
        }
    }

    /// Catégories du jeu (`Object.*Category`) → famille. `-9` n'y figure pas : c'est la
    /// catégorie fixe des gros objets, rangés par `isBigCraftable`.
    private static let byGameCategory: [Int: ItemPickerCategory] = [
        -75: .crops, -79: .crops, -80: .crops,
        -4: .fish,
        -5: .animals, -6: .animals, -18: .animals,
        -26: .artisan, -27: .artisan, -28: .artisan,
        -2: .minerals, -12: .minerals, -15: .minerals,
        -16: .resources, -81: .resources,
        -7: .cooking,
        -74: .seedsAndTrees, -19: .seedsAndTrees, -17: .seedsAndTrees,
        -24: .decoration, -8: .decoration,
    ]
}
