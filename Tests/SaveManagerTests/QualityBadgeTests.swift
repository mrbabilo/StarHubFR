import Foundation
import Testing
@testable import StarHubTHCore

/// **B6 inventaire, plan 1 tâche 5 — étoile de qualité sur l'icône.** Redessinée chez
/// nous en 10×10 pixels ; couleurs de la spec (colecrouter, MIT). Rien pour la qualité
/// normale ni pour une valeur que le jeu ne connaît pas.
@Suite struct QualityBadgeTests {
    @Test func noBadgeForNormalOrUnknown() {
        #expect(QualityBadge(quality: 0) == nil)
        #expect(QualityBadge(quality: 3) == nil)
        #expect(QualityBadge(quality: -1) == nil)
    }

    @Test func colorsFollowTheQuality() {
        #expect(QualityBadge(quality: 1)?.fill == 0xDCE6EE)
        #expect(QualityBadge(quality: 1)?.outline == 0x8196AA)
        #expect(QualityBadge(quality: 2)?.fill == 0xFFE65A)
        #expect(QualityBadge(quality: 2)?.outline == 0xBF7C22)
        #expect(QualityBadge(quality: 4)?.fill == 0xDF91ED)
        #expect(QualityBadge(quality: 4)?.outline == 0x8844AB)
    }

    @Test func starIsTenByTenAndSymmetric() {
        let rows = QualityBadge.pattern
        #expect(rows.count == QualityBadge.size)
        for row in rows {
            #expect(row.count == QualityBadge.size)
            #expect(String(row.reversed()) == row, "\(row)")
            #expect(row.allSatisfy { ".of".contains($0) }, "\(row)")
        }
        // L'étoile a un contour et un remplissage.
        #expect(rows.joined().contains("o"))
        #expect(rows.joined().contains("f"))
    }
}
