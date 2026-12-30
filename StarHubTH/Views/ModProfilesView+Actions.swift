import SwiftUI

/// Profile actions, import dialogs, and history sheet extracted from
/// `ModProfilesView` to keep each file under the convention size limit.
extension ModProfilesView {
    var historySheet: some View {
        VStack(spacing: 0) {
            HStack {
                Text(localization.L(L10n.ActivationHistory.title)).font(.headline)
                Spacer()
                Button(localization.L(L10n.Main.close)) { showHistorySheet = false }
                    .keyboardShortcut(.cancelAction)
            }
            .padding(AppDesign.Spacing.lg)
            Divider()
            ScrollView {
                ActivationHistorySection(viewModel: vm, localization: localization)
                    .padding(AppDesign.Spacing.lg)
            }
        }
        .frame(minWidth: 520, minHeight: 380)
    }

    func importFavorites(into profile: ModProfile) {
        guard !vm.favoriteMods.isEmpty else {
            vm.showModal(message: localization.L(L10n.Profiles.importFavoritesNone))
            return
        }
        if vm.activeProfileId == profile.id { profileImportingFavorites = profile }
        else { runFavoriteImport(into: profile) }
    }

    func importBlacklisted(into profile: ModProfile) {
        guard !vm.blacklistedMods.isEmpty else {
            vm.showModal(message: localization.L(L10n.Profiles.importBlacklistedNone))
            return
        }
        if vm.activeProfileId == profile.id { profileImportingBlacklisted = profile }
        else { runBlacklistedImport(into: profile) }
    }

    func runFavoriteImport(into profile: ModProfile) {
        let result = vm.importFavorites(into: profile.id)
        var lines: [String] = []
        if result.ids.isEmpty {
            lines.append(String(format: localization.L(L10n.Profiles.importFavoritesNothingNew), profile.name))
        } else {
            lines.append(String(format: localization.L(L10n.Profiles.importFavoritesDone), result.ids.count, profile.name))
        }
        if !result.unresolved.isEmpty {
            lines.append(String(format: localization.L(L10n.Profiles.importFavoritesUnresolved),
                                result.unresolved.count, result.unresolved.joined(separator: ", ")))
        }
        vm.showModal(message: lines.joined(separator: "\n\n"))
    }

    func runBlacklistedImport(into profile: ModProfile) {
        let result = vm.importBlacklisted(into: profile.id)
        var lines: [String] = []
        if result.ids.isEmpty {
            lines.append(String(format: localization.L(L10n.Profiles.importBlacklistedNothingNew), profile.name))
        } else {
            lines.append(String(format: localization.L(L10n.Profiles.importBlacklistedDone), result.ids.count, profile.name))
        }
        if !result.unresolved.isEmpty {
            lines.append(String(format: localization.L(L10n.Profiles.importBlacklistedUnresolved),
                                result.unresolved.count, result.unresolved.joined(separator: ", ")))
        }
        vm.showModal(message: lines.joined(separator: "\n\n"))
    }

    var profileDeletionMessage: String {
        var lines = [localization.L(L10n.Profiles.deleteNote), localization.L(L10n.Profiles.deleteKeepsMods)]
        if deletionConfigCount > 0 {
            lines.append("\n" + String(format: localization.L(L10n.Profiles.deleteDropsConfigs), Int64(deletionConfigCount)))
        }
        return lines.joined(separator: "\n")
    }

    var deletionConfigCount: Int {
        guard let target = profileToDelete else { return 0 }
        return ProfileConfigOverview.load(profileId: target.id, installed: vm.mods.flattenedMods).total
    }

    var deletionSuccessors: [ModProfile] {
        guard let target = profileToDelete, vm.activeProfileId == target.id else { return [] }
        return profiles.filter { $0.id != target.id }
    }

    var trimmedNewProfileName: String { newProfileName.trimmingCharacters(in: .whitespacesAndNewlines) }

    func presentNewProfileAlert() {
        newProfileName = localization.L(L10n.Profiles.defaultNewName)
        isShowingNewProfileAlert = true
    }

    func createProfile(seed: ProfileSeed) {
        let name = trimmedNewProfileName
        guard !name.isEmpty else { return }
        vm.createProfile(name: name, seed: seed)
        newProfileName = ""
    }

    func consumePreviewRequest() {
        guard let id = navigation.pendingProfilePreview else { return }
        navigation.pendingProfilePreview = nil
        profileSheet = profiles.first { $0.id == id }.map { .init(profile: $0, focus: .preview) }
    }
}
