import Foundation

/// Qualité d'un objet (`<quality>` d'un `<Item xsi:type="Object">`) : 3 n'existe
/// pas dans le jeu, l'iridium vaut 4. Absent = normale.
enum ItemQuality: Int, CaseIterable, Sendable {
    case normal = 0
    case silver = 1
    case gold = 2
    case iridium = 4
}

/// L'étoile de qualité posée sur l'icône (B6 inventaire, tâche 5) : 10×10 pixels
/// redessinés chez nous, couleurs relevées chez colecrouter (MIT, `eecd0c2`).
/// `nil` pour la qualité normale et pour une valeur inconnue : rien n'est dessiné.
struct QualityBadge: Equatable, Sendable {
    /// Couleurs `0xRRGGBB`.
    let fill: UInt32
    let outline: UInt32

    init?(quality: Int) {
        switch ItemQuality(rawValue: quality) {
        case .silver: (fill, outline) = (0xDCE6EE, 0x8196AA)
        case .gold: (fill, outline) = (0xFFE65A, 0xBF7C22)
        case .iridium: (fill, outline) = (0xDF91ED, 0x8844AB)
        case .normal, nil: return nil
        }
    }

    static let size = 10

    /// Une chaîne par rang, de haut en bas : `o` contour, `f` remplissage, `.` vide.
    static let pattern = [
        "....oo....",
        "...offo...",
        "oooffffooo",
        "offffffffo",
        ".offffffo.",
        "..offffo..",
        ".offffffo.",
        ".offooffo.",
        "offo..offo",
        "oo......oo",
    ]
}
