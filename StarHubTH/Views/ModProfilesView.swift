import SwiftUI

struct ModProfilesView: View {
    var vm: StarHubTHViewModel
    @ObservedObject var localization: LocalizationStore
    /// Bound to `MainView.currentTab` so "Manage mods" can jump to the Mods page.
    @Binding var currentTab: SidebarDestination

    @State private var searchText = ""
    @FocusState private var searchFocused: Bool
    @State private var selection: Set<UUID> = []
    @State private var sortOrder: [KeyPathComparator<ProfileTableEntry>] = [
        .init(\.activeRank, order: .forward),
        .init(\.name, order: .forward)
    ]

    @State var isShowingNewProfileAlert = false
    @State var newProfileName = ""
    @State var renamingProfile: ModProfile?
    @State var renameText = ""
    @State var profileToDelete: ModProfile?
    @State var profileSheet: ProfileDiagnosticsView.Request?
    @State var profileImportingFavorites: ModProfile?
    @State var profileImportingBlacklisted: ModProfile?
    @State var showHistorySheet = false

    private var trimmedSearch: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var tableEntries: [ProfileTableEntry] {
        let scanned = vm.scanStore.mods
        let flattened = scanned.flattenedMods
        let installedIds = scanned.allUniqueIds
        let needle = trimmedSearch

        let filtered = needle.isEmpty
            ? profiles
            : profiles.filter { $0.name.localizedCaseInsensitiveContains(needle) }

        let entries = filtered.map { profile -> ProfileTableEntry in
            let missingCount = ProfileDiagnostics.missingMods(
                in: profile,
                installedUniqueIds: installedIds,
                backupNames: [:],
                nexusHints: [:]
            ).count
            let gapCount = ProfileDiagnostics.dependencyGaps(
                in: profile,
                installedMods: flattened
            ).count
            let configs = ProfileConfigOverview.load(profileId: profile.id, installed: flattened)
            return ProfileTableEntry(
                profile: profile,
                isActive: vm.activeProfileId == profile.id,
                modCount: profile.enabledModIds.count,
                issueCount: missingCount + gapCount,
                configCount: configs.total,
                hasOrphanConfigs: !configs.orphans.isEmpty,
                translation: vm.translationSummary(for: profile)
            )
        }
        return entries.sorted(using: sortOrder)
    }

    private var actionTargetEntry: ProfileTableEntry? {
        let entries = tableEntries
        if selection.count == 1, let id = selection.first,
           let match = entries.first(where: { $0.id == id }) {
            return match
        }
        return entries.first(where: \.isActive) ?? entries.first
    }

    var body: some View {
        VStack(spacing: 0) {
            PageHeader(icon: "person.2.fill", title: localization.L(L10n.Profiles.title),
                       subtitle: headerSummary) {
                AdaptiveLabels {
                    HStack(spacing: AppDesign.Spacing.sm) {
                        Button { showHistorySheet = true } label: {
                            Label(localization.L(L10n.Mods.tabHistory), systemImage: "clock.arrow.circlepath")
                        }
                        .buttonStyle(.bordered).focusRing(cornerRadius: 5)
                        .controlSize(.small)
                        .help(localization.L(L10n.Mods.tabHistory))

                        Button(action: presentNewProfileAlert) {
                            Label(localization.L(L10n.Profiles.addProfile), systemImage: "plus")
                        }
                        .buttonStyle(.borderedProminent).focusRing(cornerRadius: 5)
                        .controlSize(.small)
                        .help(localization.L(L10n.Profiles.addProfile))
                    }
                }
            }
            .padding(.horizontal, AppDesign.Spacing.xl)
            .padding(.vertical, AppDesign.Spacing.md)
            .background(Color(nsColor: .controlBackgroundColor))

            Divider()
            KeybindPlanProfileBanner(viewModel: vm, localization: localization)

            if profiles.isEmpty {
                ContentUnavailableView {
                    Label(localization.L(L10n.Profiles.noProfiles), systemImage: "person.2.slash")
                } actions: {
                    Button(localization.L(L10n.Profiles.addProfile)) { presentNewProfileAlert() }
                        .buttonStyle(.borderedProminent)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                searchAndActionBar
                Divider()

                let entries = tableEntries
                if entries.isEmpty {
                    ContentUnavailableView {
                        Label(localization.L(L10n.Discovery.noMatch), systemImage: "magnifyingglass")
                    } actions: {
                        Button(localization.L(L10n.Discovery.clearSearch)) { searchText = "" }
                            .buttonStyle(.bordered)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ModProfilesTable(
                        viewModel: vm,
                        localization: localization,
                        entries: entries,
                        selection: $selection,
                        sortOrder: $sortOrder,
                        onManage: { profile in
                            vm.applyProfile(id: profile.id)
                            currentTab = .mods
                        },
                        onOpenSheet: { profile, focus in
                            profileSheet = .init(profile: profile, focus: focus)
                        },
                        contextActions: { row in AnyView(profileContextActions(for: row)) }
                    )
                }

                statusBar
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppDesign.Color.windowBg)
        .sheet(isPresented: $showHistorySheet) { historySheet }
        .alert(localization.L(L10n.Profiles.createNewProfile), isPresented: $isShowingNewProfileAlert) {
            TextField(localization.L(L10n.Profiles.profileNamePlaceholder), text: $newProfileName)
            Button(localization.L(L10n.Profiles.createEmpty)) { createProfile(seed: .empty) }
                .disabled(trimmedNewProfileName.isEmpty)
            Button(localization.L(L10n.Profiles.createFromCurrent)) { createProfile(seed: .currentlyEnabledMods) }
                .disabled(trimmedNewProfileName.isEmpty)
            Button(localization.L(L10n.Profiles.cancel), role: .cancel) { newProfileName = "" }
        } message: {
            Text(localization.L(L10n.Profiles.newProfileNote))
        }
        .alert(localization.L(L10n.Profiles.renameTitle), isPresented: Binding(
            get: { renamingProfile != nil },
            set: { if !$0 { renamingProfile = nil } }
        )) {
            TextField(localization.L(L10n.Profiles.profileNamePlaceholder), text: $renameText)
            Button(localization.L(L10n.Profiles.save)) {
                let name = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
                if let p = renamingProfile, !name.isEmpty { vm.renameProfile(id: p.id, newName: name) }
                renamingProfile = nil
            }
            Button(localization.L(L10n.Profiles.cancel), role: .cancel) { renamingProfile = nil }
        }
        .confirmationDialog(
            profileToDelete.map { String(format: localization.L(L10n.Profiles.deleteConfirm), $0.name) } ?? "",
            isPresented: Binding(get: { profileToDelete != nil }, set: { if !$0 { profileToDelete = nil } }),
            titleVisibility: .visible
        ) {
            ForEach(deletionSuccessors) { successor in
                Button(String(format: localization.L(L10n.Profiles.deleteActivateNamed), successor.name)) {
                    if let p = profileToDelete {
                        vm.deleteProfile(id: p.id)
                        vm.applyProfile(id: successor.id)
                    }
                    profileToDelete = nil
                }
                .disabled(vm.isApplyingProfile)
            }
            Button(deletionSuccessors.isEmpty
                   ? localization.L(L10n.Profiles.delete)
                   : localization.L(L10n.Profiles.deleteWithoutActivating),
                   role: .destructive) {
                if let p = profileToDelete { vm.deleteProfile(id: p.id) }
                profileToDelete = nil
            }
            Button(localization.L(L10n.Profiles.cancel), role: .cancel) { profileToDelete = nil }
        } message: {
            Text(profileDeletionMessage)
        }
        .confirmationDialog(
            profileImportingFavorites.map {
                String(format: localization.L(L10n.Profiles.importFavoritesConfirm), $0.name)
            } ?? "",
            isPresented: Binding(get: { profileImportingFavorites != nil },
                                 set: { if !$0 { profileImportingFavorites = nil } }),
            titleVisibility: .visible
        ) {
            Button(localization.L(L10n.Profiles.importFavoritesConfirmAction)) {
                if let p = profileImportingFavorites { runFavoriteImport(into: p) }
                profileImportingFavorites = nil
            }
            Button(localization.L(L10n.Profiles.cancel), role: .cancel) { profileImportingFavorites = nil }
        }
        .confirmationDialog(
            profileImportingBlacklisted.map {
                String(format: localization.L(L10n.Profiles.importBlacklistedConfirm), $0.name)
            } ?? "",
            isPresented: Binding(get: { profileImportingBlacklisted != nil },
                                 set: { if !$0 { profileImportingBlacklisted = nil } }),
            titleVisibility: .visible
        ) {
            Button(localization.L(L10n.Profiles.importBlacklistedConfirmAction)) {
                if let p = profileImportingBlacklisted { runBlacklistedImport(into: p) }
                profileImportingBlacklisted = nil
            }
            Button(localization.L(L10n.Profiles.cancel), role: .cancel) { profileImportingBlacklisted = nil }
        }
        .task { vm.refreshProfileTranslationCoverage() }
        .onAppear(perform: consumePreviewRequest)
        .onChange(of: navigation.pendingProfilePreview) { _, _ in consumePreviewRequest() }
        .sheet(item: $profileSheet) { request in
            ProfileDiagnosticsView(
                viewModel: vm,
                localization: localization,
                profile: request.profile,
                isPresented: Binding(get: { profileSheet != nil },
                                     set: { if !$0 { profileSheet = nil } }),
                onOpenTranslation: { folderName in
                    vm.openTranslation(forFolder: folderName)
                    currentTab = .mods
                },
                focus: request.focus
            )
        }
    }

    // MARK: - Subviews

    private var searchAndActionBar: some View {
        HStack(spacing: AppDesign.Spacing.sm) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(AppDesign.Font.footnote)
                    .foregroundStyle(.secondary)
                TextField(localization.L(L10n.Mods.searchMods), text: $searchText)
                    .textFieldStyle(.plain)
                    .font(AppDesign.Font.caption)
                    .searchFieldShortcut($searchFocused)
                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(AppDesign.Font.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .iconHelp(localization.L(L10n.Discovery.clearSearch))
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(RoundedRectangle(cornerRadius: 6)
                .fill(Color(nsColor: .controlBackgroundColor)))

            if let target = actionTargetEntry {
                AdaptiveLabels {
                    HStack(spacing: AppDesign.Spacing.xs) {
                        if !target.isActive {
                            Button { vm.applyProfile(id: target.id) } label: {
                                Label(localization.L(L10n.Profiles.activate), systemImage: "checkmark.circle")
                            }
                            .buttonStyle(.bordered).focusRing(cornerRadius: 5)
                            .controlSize(.small)
                            .disabled(vm.isApplyingProfile)
                            .help(localization.L(L10n.Profiles.activate))
                        }

                        Button {
                            vm.applyProfile(id: target.id)
                            currentTab = .mods
                        } label: {
                            Label(localization.L(L10n.Profiles.manageMods), systemImage: "slider.horizontal.3")
                        }
                        .buttonStyle(.bordered).focusRing(cornerRadius: 5)
                        .controlSize(.small)
                        .disabled(vm.isApplyingProfile)
                        .help(localization.L(L10n.Profiles.manageMods))
                    }
                }

                Menu {
                    profileContextActions(for: target)
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .menuStyle(.borderlessButton)
                .fixedSize()
                .iconHelp(localization.L(L10n.Mods.moreActions))
            }
        }
        .padding(.horizontal, AppDesign.Spacing.xl)
        .padding(.vertical, AppDesign.Spacing.sm)
    }

    @ViewBuilder
    private func profileContextActions(for row: ProfileTableEntry) -> some View {
        Button(localization.L(L10n.ProfilePreview.menuEntry)) {
            profileSheet = .init(profile: row.profile, focus: .preview)
        }
        Button(localization.L(L10n.Profiles.rename)) {
            renamingProfile = row.profile
            renameText = row.profile.name
        }
        Button(localization.L(L10n.Profiles.duplicate)) { vm.duplicateProfile(id: row.id) }
        Divider()
        Button(localization.L(L10n.Profiles.importFavorites)) { importFavorites(into: row.profile) }
            .disabled(vm.isApplyingProfile)
        Button(localization.L(L10n.Profiles.importBlacklisted)) { importBlacklisted(into: row.profile) }
            .disabled(vm.isApplyingProfile)
        if !vm.isDefaultProfile(row.id) {
            Divider()
            Button(localization.L(L10n.Profiles.delete), role: .destructive) {
                profileToDelete = row.profile
            }
        }
    }

    private var statusBar: some View {
        VStack(spacing: 0) {
            Divider()
            HStack {
                Text(headerSummary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, AppDesign.Spacing.xl)
            .padding(.vertical, AppDesign.Spacing.xs)
        }
        .background(.bar)
    }
}
