import SwiftUI

/// Les trois confirmations de la vue passent par **un seul** modificateur
/// `.alert` — patron `SaveEditorConfirmation` (`SavesView.swift`) : deux
/// présentateurs sur la même vue ne se présentent pas tous les deux.
enum ModConfigBackupsConfirmation {
    case restore(ModConfigBackup, [ModConfigBackupItem])
    case delete(ModConfigBackup, soleCopy: [String])
    case cleanup(String)
}

struct ModConfigBackupsView: View {
    var vm: StarHubTHViewModel
    @ObservedObject var localization: LocalizationStore
    /// R8 — le mod venu de l'éditeur de config (« Toutes les sauvegardes de ce mod… »).
    @Binding var modFilter: String?

    @State var backups: [ModConfigBackup] = []
    @AppStorage("configBackupsByDate") private var byDate = false
    @State private var search = ""
    @FocusState private var searchFocused: Bool
    @State private var expandedMods: Set<String> = []
    @State private var comparing: ConfigBackupBrowser.Version?

    @State var expandedBackupId: UUID?
    @State var selectedItemIds: Set<UUID> = []
    @State var isBusy = false
    @State var confirmation: ModConfigBackupsConfirmation?

    private func visibleItems(_ backup: ModConfigBackup) -> [ModConfigBackupItem] {
        let needle = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return backup.items.filter {
            (modFilter == nil || $0.modFolderName == modFilter)
                && ConfigBackupBrowser.matches($0, needle)
        }
    }

    private var shown: [ModConfigBackup] {
        backups.filter { !visibleItems($0).isEmpty }
    }

    private var groups: [ConfigBackupBrowser.ModGroup] {
        ConfigBackupBrowser.groups(from: backups, search: search)
            .filter { modFilter == nil || $0.folderName == modFilter }
    }

    var createDisabledReason: String? {
        if vm.gameDir.isEmpty { return localization.L(L10n.ModConfigBackups.noGameDir) }
        if vm.enabledMods.isEmpty { return localization.L(L10n.ModConfigBackups.noEnabledMods) }
        return nil
    }

    private var expandedBackup: ModConfigBackup? {
        guard byDate, let id = expandedBackupId else { return nil }
        return shown.first { $0.id == id }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()

            if byDate ? shown.isEmpty : groups.isEmpty {
                emptyState
            } else if byDate {
                ModConfigBackupsByDateTable(
                    localization: localization,
                    backups: shown,
                    visibleItems: visibleItems,
                    expandedBackupId: $expandedBackupId,
                    selectedItemIds: $selectedItemIds,
                    onToggleExpand: toggleExpand,
                    onDelete: askDelete
                )
            } else {
                ModConfigBackupsByMod(
                    localization: localization,
                    groups: groups,
                    expanded: $expandedMods,
                    restore: { confirmation = .restore($0, [$1].compactMap(\.configOnly)) },
                    compare: { comparing = $0 },
                    showRecoverable: { vm.navigationStore.backupsSegment = .files }
                )
            }

            statusBar
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear { reload() }
        .sheet(item: $comparing) { version in
            ConfigBackupCompareSheet(localization: localization, version: version,
                                     currentURL: currentConfigURL(version.item.modFolderName))
        }
        .onChange(of: modFilter, initial: true) { _, folder in
            if let folder { expandedMods.insert(folder); byDate = false }
        }
        .alert(confirmationTitle,
               isPresented: Binding(get: { confirmation != nil },
                                    set: { if !$0 { confirmation = nil } }),
               presenting: confirmation) { pending in
            switch pending {
            case .restore(let backup, let items):
                Button(localization.L(L10n.ModConfigBackups.restoreBackup), role: .destructive) {
                    performRestore(backup, items)
                }
                Button(localization.L(L10n.ModConfigBackups.cancel), role: .cancel) { }
            case .delete(let backup, _):
                Button(localization.L(L10n.ModConfigBackups.deleteBackup), role: .destructive) {
                    performDelete(backup)
                }
                Button(localization.L(L10n.ModConfigBackups.cancel), role: .cancel) { }
            case .cleanup:
                Button(localization.L(L10n.Main.ok)) { }
            }
        } message: { pending in
            switch pending {
            case .restore(_, let items): Text(restoreWarning(items))
            case .delete(_, let soleCopy): if !soleCopy.isEmpty { Text(soleCopyMessage(soleCopy)) }
            case .cleanup(let message): Text(message)
            }
        }
    }

    private var confirmationTitle: String {
        switch confirmation {
        case .restore: return localization.L(L10n.ModConfigBackups.restoreWarning)
        case .delete: return localization.L(L10n.ModConfigBackups.deleteConfirm)
        case .cleanup: return localization.L(L10n.ModConfigBackups.title)
        case nil: return ""
        }
    }

    // MARK: - Header & Status Bar

    private var header: some View {
        HStack(spacing: AppDesign.Spacing.sm) {
            Picker(localization.L(L10n.A11y.configBackupsGrouping), selection: $byDate) {
                Text(localization.L(L10n.ModConfigBackups.byMod)).tag(false)
                Text(localization.L(L10n.ModConfigBackups.byDate)).tag(true)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()

            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(AppDesign.Font.footnote)
                    .foregroundStyle(.secondary)
                TextField(localization.L(L10n.ModConfigBackups.search), text: $search)
                    .textFieldStyle(.plain)
                    .font(AppDesign.Font.caption)
                    .searchFieldShortcut($searchFocused)
                if !search.isEmpty {
                    Button { search = "" } label: {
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

            AdaptiveLabels {
                Button(action: createBackup) {
                    if isBusy {
                        ProgressView().controlSize(.small)
                    } else {
                        Label(localization.L(L10n.ModConfigBackups.createBackup), systemImage: "plus.circle.fill")
                    }
                }
                .buttonStyle(.borderedProminent).focusRing(cornerRadius: 5)
                .controlSize(.small)
                .disabled(isBusy || createDisabledReason != nil)
                .help(createDisabledReason ?? localization.L(L10n.ModConfigBackups.createBackup))
            }
        }
        .padding(.horizontal, AppDesign.Spacing.xl)
        .padding(.vertical, AppDesign.Spacing.sm)
    }

    @ViewBuilder
    private var emptyState: some View {
        let needle = search.trimmingCharacters(in: .whitespacesAndNewlines)
        if backups.isEmpty || needle.isEmpty {
            ContentUnavailableView {
                Label(localization.L(L10n.ModConfigBackups.noBackups), systemImage: "archivebox")
            } actions: {
                if createDisabledReason == nil {
                    Button { createBackup() } label: {
                        Label(localization.L(L10n.ModConfigBackups.createBackup), systemImage: "plus")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isBusy)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ContentUnavailableView {
                Label(String(format: localization.L(L10n.ModInstall.backupsNoMatch), needle),
                      systemImage: "magnifyingglass")
            } actions: {
                Button(localization.L(L10n.Discovery.clearSearch)) { search = "" }
                    .buttonStyle(.bordered)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var statusBar: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: AppDesign.Spacing.sm) {
                Text(byDate
                     ? String(format: localization.L(L10n.ModConfigBackups.headerCount), Int64(shown.count))
                     : String(format: localization.L(L10n.ModConfigBackups.modsCount), Int64(groups.count)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                if let modFilter {
                    Button { self.modFilter = nil } label: {
                        Label(modFilter, systemImage: "xmark.circle.fill")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                    .help(localization.L(L10n.Backups.configFilterClear))
                }

                Spacer(minLength: AppDesign.Spacing.sm)

                if let activeBackup = expandedBackup {
                    let items = visibleItems(activeBackup)
                    let restorableCount = items.filter { selectedItemIds.contains($0.id) && $0.configOnly != nil }.count
                    AdaptiveLabels {
                        HStack(spacing: AppDesign.Spacing.xs) {
                            Button {
                                selectedItemIds = Set(items.filter { $0.configOnly != nil }.map(\.id))
                            } label: {
                                Label(localization.L(L10n.ModConfigBackups.checkAll), systemImage: "checkmark.circle")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                            .help(localization.L(L10n.ModConfigBackups.checkAll))

                            Button { selectedItemIds = [] } label: {
                                Label(localization.L(L10n.ModConfigBackups.checkNone), systemImage: "circle")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.mini)
                            .help(localization.L(L10n.ModConfigBackups.checkNone))

                            Button {
                                let picked = items.filter { selectedItemIds.contains($0.id) }.compactMap(\.configOnly)
                                confirmation = .restore(activeBackup, picked)
                            } label: {
                                Label(String(format: localization.L(L10n.ModConfigBackups.restoreCount), restorableCount),
                                      systemImage: "arrow.uturn.backward")
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.mini)
                            .disabled(restorableCount == 0)
                            .help(String(format: localization.L(L10n.ModConfigBackups.restoreCount), restorableCount))
                        }
                    }
                }
            }
            .padding(.horizontal, AppDesign.Spacing.xl)
            .padding(.vertical, AppDesign.Spacing.xs)
        }
        .background(.bar)
    }
}
