import Foundation

/// Les familles d'objets que l'éditeur illustre sans les éditer : armes, outils,
/// chapeaux, bottes, chemises, pantalons, meubles (B6 inventaire, plan 1 tâche 4).
/// Les objets simples et les gros objets gardent leur chemin propre ; `objectSprite` :
/// anneau ou torche, un objet du jeu (table `Objects`, planche des objets) jamais édité.
enum ItemFamily: String, Codable, Sendable, Hashable {
    case weapon, tool, hat, boots, shirt, pants, furniture, objectSprite
}

/// Où et comment découper l'icône de chaque famille : planche par défaut, taille de
/// case, position d'un index. Valeurs relevées sur le jeu 1.6 (colecrouter,
/// `src/lib/ui/art/Sprite.svelte.ts`, MIT, `eecd0c2` — voir `docs/SOURCES.md`).
/// Type pur : aucune donnée du jeu.
enum ItemSpriteRules {
    struct Size: Codable, Equatable, Sendable {
        let width: Int
        let height: Int
    }

    struct Rect: Equatable, Sendable {
        let x: Int
        let y: Int
        let width: Int
        let height: Int
    }

    /// La planche d'une famille quand l'entrée ne nomme pas de `Texture`.
    static func defaultSheet(_ family: ItemFamily) -> String {
        switch family {
        case .weapon: "TileSheets/weapons"
        case .tool: "TileSheets/tools"
        case .hat: "Characters/Farmer/hats"
        case .boots, .objectSprite: "Maps/springobjects"
        case .shirt: "Characters/Farmer/shirts"
        case .pants: "Characters/Farmer/pants"
        case .furniture: "TileSheets/furniture"
        }
    }

    /// La taille de l'icône : fixe par famille, celle du meuble vient de son entrée.
    static func cellSize(_ family: ItemFamily, furniture: Size?) -> Size {
        switch family {
        case .hat: Size(width: 20, height: 20)
        case .shirt: Size(width: 8, height: 8)
        case .furniture: furniture ?? Size(width: 16, height: 32)
        case .weapon, .tool, .boots, .pants, .objectSprite: Size(width: 16, height: 16)
        }
    }

    /// La case `index` de la planche, `nil` si l'index est négatif, la planche trop
    /// étroite pour la famille ou si la case dépasse la planche — l'objet reste sans icône.
    static func sourceRect(family: ItemFamily, index: Int, sheetWidth: Int, sheetHeight: Int,
                           size: Size?) -> Rect? {
        guard index >= 0, sheetWidth > 0 else { return nil }
        let cell = cellSize(family, furniture: size)
        let x: Int, y: Int
        switch family {
        case .hat:
            // Une ligne de 80 px par rang : quatre directions de 20 px par chapeau.
            (x, y) = (index * 20 % sheetWidth, index * 20 / sheetWidth * 80)
        case .pants:
            // Blocs de 192 px, pas de 688 px, l'icône sous les 672 px d'animation.
            let columns = sheetWidth / 192
            guard columns > 0 else { return nil }
            (x, y) = (192 * (index % columns), 688 * (index / columns) + 672)
        case .shirt:
            // La moitié gauche porte les bases, la droite les masques de teinte.
            let half = sheetWidth / 2
            guard half >= 8 else { return nil }
            (x, y) = (index * 8 % half, index * 8 / half * 32)
        case .furniture:
            // Les index comptent des cellules de 16 px, quelle que soit la taille dessinée.
            (x, y) = (index * 16 % sheetWidth, index * 16 / sheetWidth * 16)
        case .weapon, .tool, .boots, .objectSprite:
            (x, y) = (index * 16 % sheetWidth, index * 16 / sheetWidth * 16)
        }
        guard x + cell.width <= sheetWidth, y + cell.height <= sheetHeight else { return nil }
        return Rect(x: x, y: y, width: cell.width, height: cell.height)
    }

    /// Le masque de teinte d'une chemise : même case, moitié droite de la planche.
    static func shirtMask(of base: Rect, sheetWidth: Int) -> Rect? {
        let x = base.x + sheetWidth / 2
        guard x + base.width <= sheetWidth else { return nil }
        return Rect(x: x, y: base.y, width: base.width, height: base.height)
    }

    /// Champs d'un texte `a/b/c` de famille : nom affiché, index, planche ; `nil` hors chapeau, botte, meuble.
    static func recordFields(_ family: ItemFamily) -> (name: Int, sprite: Int, texture: Int)? {
        switch family {
        case .hat: (5, 6, 7)
        case .boots: (6, 8, 9)
        case .furniture: (7, 8, 9)
        default: nil
        }
    }

    /// La taille dessinée d'un meuble : `tilesheetSize` (« largeur hauteur » en cases de
    /// 16 px) quand elle est écrite, sinon la taille de son type.
    static func furnitureSize(type: String, tilesheetSize: String?) -> Size {
        let parts = (tilesheetSize ?? "").split(separator: " ").compactMap { Int($0) }
        if parts.count == 2, parts[0] > 0, parts[1] > 0 { return Size(width: parts[0] * 16, height: parts[1] * 16) }
        let key = type.lowercased().replacingOccurrences(of: " ", with: "")
        return furnitureDefaultSizes[key] ?? Size(width: 16, height: 32)
    }

    private static let furnitureDefaultSizes: [String: Size] = [
        "chair": Size(width: 16, height: 32), "bench": Size(width: 32, height: 32),
        "couch": Size(width: 48, height: 32), "armchair": Size(width: 32, height: 32),
        "dresser": Size(width: 32, height: 32), "longtable": Size(width: 80, height: 48),
        "painting": Size(width: 32, height: 32), "lamp": Size(width: 16, height: 48),
        "decor": Size(width: 16, height: 32), "other": Size(width: 16, height: 32),
        "bookcase": Size(width: 32, height: 48), "table": Size(width: 32, height: 48),
        "rug": Size(width: 48, height: 32), "window": Size(width: 16, height: 32),
        "fireplace": Size(width: 32, height: 80), "bed": Size(width: 16, height: 32),
        "torch": Size(width: 16, height: 32), "sconce": Size(width: 16, height: 32),
    ]
}
