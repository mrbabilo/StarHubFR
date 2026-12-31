import SwiftUI

/// Remplit le cache des objets et icônes des packs Content Patcher (`cachedRead`, gardé
/// sur disque) dès que la liste des mods est là, puis à chaque changement de la liste :
/// une partie ouverte ensuite le lit sans attendre. Le premier remplissage prend ~1 min ;
/// les suivants ne relisent que les mods mis à jour ou ajoutés. Hors du fil principal,
/// priorité basse ; deux secondes de calme d'abord, la liste bouge pendant un scan.
struct ModItemsCacheWarmer: ViewModifier {
    var vm: StarHubTHViewModel
    @ObservedObject var localization: LocalizationStore

    func body(content: Content) -> some View {
        content.task(id: vm.mods) {
            let mods = vm.mods
            guard !mods.isEmpty, let modsRoot = GameCatalog.modsFolder(gameDir: vm.gameDir)?.path else { return }
            do { try await Task.sleep(for: .seconds(2)) } catch { return }
            let language = GameCatalog.gameLanguage(appLanguage: localization.currentLanguage)
            _ = await Task.detached(priority: .background) {
                ContentPatcherObjects.cachedRead(mods: mods, modsRoot: modsRoot, language: language, disk: .forApp)
            }.value
        }
    }
}
