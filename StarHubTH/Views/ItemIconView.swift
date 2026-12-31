import SwiftUI

/// B6-C3 — l'icône du jeu d'un objet du sac ou d'un coffre : cadre fixe
/// 32×32 pt pour que les rangées restent alignées, pixelisée
/// (`interpolation(.none)`) et centrée dans son cadre (un gros objet 16×32
/// y tient entier). Purement décorative : cachée à l'accessibilité, aucun
/// texte. `nil` : l'espace de l'icône reste, rien ne s'affiche — le nom
/// seul, comme avant.
struct ItemIconView: View {
    let image: CGImage?
    /// `<quality>` de la case : une étoile en pixels au coin bas-gauche pour argent, or
    /// et iridium (`QualityBadge`), rien sinon. Décorative : le menu de qualité porte
    /// l'information pour l'accessibilité.
    var quality: Int = 0

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let image {
                Image(decorative: image, scale: 1)
                    .resizable()
                    .interpolation(.none)
                    .scaledToFit()
            }
            if image != nil, let badge = QualityBadge(quality: quality) {
                QualityBadgeView(badge: badge)
            }
        }
        .frame(width: 32, height: 32)
        .accessibilityHidden(true)
    }
}

/// L'étoile de qualité, pixel par pixel (1,2 pt par pixel : 12 pt sur l'icône de 32).
private struct QualityBadgeView: View {
    let badge: QualityBadge
    private static let pixel: CGFloat = 1.2

    var body: some View {
        Canvas { context, _ in
            for (y, row) in QualityBadge.pattern.enumerated() {
                for (x, mark) in row.enumerated() where mark != "." {
                    let rect = CGRect(x: CGFloat(x) * Self.pixel, y: CGFloat(y) * Self.pixel,
                                      width: Self.pixel, height: Self.pixel)
                    context.fill(Path(rect), with: .color(Self.color(mark == "o" ? badge.outline : badge.fill)))
                }
            }
        }
        .frame(width: CGFloat(QualityBadge.size) * Self.pixel, height: CGFloat(QualityBadge.size) * Self.pixel)
    }

    private static func color(_ rgb: UInt32) -> Color {
        Color(red: Double(rgb >> 16 & 0xFF) / 255, green: Double(rgb >> 8 & 0xFF) / 255, blue: Double(rgb & 0xFF) / 255)
    }
}
