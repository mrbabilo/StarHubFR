import SwiftUI

/// Garde du changement d'onglet : quitter la page d'une partie en cours de saisie remet
/// l'onglet en place et demande « abandonner les modifications ? ». Sur « Abandonner »,
/// l'éditeur se ferme puis l'onglet demandé s'ouvre ; sur « Annuler », rien ne bouge.
/// Porte aussi l'alerte des retours ← → suspendus par `NavigationStore.confirmLeaving`.
struct SaveLeaveGuard: ViewModifier {
    @Binding var currentTab: SidebarDestination
    let navigation: NavigationStore
    @ObservedObject var localization: LocalizationStore
    let onTabChange: () -> Void
    /// L'onglet vient d'être remis par la garde : ce retour n'est pas une navigation.
    @State private var reverting = false

    func body(content: Content) -> some View {
        content
            .onChange(of: currentTab) { old, new in
                if reverting { reverting = false; return }
                let tab = $currentTab
                if navigation.confirmLeaving(old, then: { [navigation] in
                    navigation.setEditingSave(nil)
                    tab.wrappedValue = new
                }) {
                    reverting = true
                    currentTab = old
                    return
                }
                onTabChange()
            }
            .alert(localization.L(L10n.Saves.discardChangesTitle),
                   isPresented: Binding(get: { navigation.pendingLeave != nil },
                                        set: { if !$0 { navigation.pendingLeave = nil } })) {
                Button(localization.L(L10n.Saves.discardChanges), role: .destructive) {
                    let leave = navigation.pendingLeave
                    navigation.pendingLeave = nil
                    leave?()
                }
                Button(localization.L(L10n.Saves.cancel), role: .cancel) { navigation.pendingLeave = nil }
            } message: {
                Text(localization.L(L10n.Saves.discardChangesMsg))
            }
    }
}
