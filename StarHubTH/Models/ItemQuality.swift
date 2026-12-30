import Foundation

/// Qualité d'un objet (`<quality>` d'un `<Item xsi:type="Object">`) : 3 n'existe
/// pas dans le jeu, l'iridium vaut 4. Absent = normale.
enum ItemQuality: Int, CaseIterable, Sendable {
    case normal = 0
    case silver = 1
    case gold = 2
    case iridium = 4
}
