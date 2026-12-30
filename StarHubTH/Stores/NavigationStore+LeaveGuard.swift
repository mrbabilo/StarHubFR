import Foundation

extension NavigationStore {
    /// Quitter `tab` (onglet, ← →) perdrait la saisie non enregistrée d'une partie : l'action
    /// est alors suspendue (`pendingLeave`) jusqu'à « Abandonner » et `true` est rendu ; sinon
    /// rien n'est suspendu et l'appelant poursuit.
    func confirmLeaving(_ tab: SidebarDestination, then action: @escaping () -> Void) -> Bool {
        guard TabChangePlan.mustConfirmLeaving(tab, unsavedEdits: editSession?.changeCount ?? 0) else { return false }
        pendingLeave = action
        return true
    }
}
