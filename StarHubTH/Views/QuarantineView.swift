import SwiftUI

// MARK: - Quarantine View

/// Shows quarantined items on disk in a native Finder-style sortable `Table`,
/// alongside duplicate/review advisories from the last folder-repair report.
/// Quarantined items are never deleted directly — "empty" moves them to the
/// Mac Trash where they can be recovered until the user empties the Trash.
struct QuarantineView: View {
    var vm: StarHubTHViewModel
    @ObservedObject var localization: LocalizationStore

    @State private var searchText = ""
    @FocusState private var searchFocused: Bool
    @State private var selection: Set<String> = []
    @State private var sortOrder: [KeyPathComparator<QuarantineTableRow>] = [
        .init(\.sortDate, order: .reverse),
        .init(\.name, order: .forward)
    ]
    @State private var showEmptyConfirmation = false

    private var trimmedSearch: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var allRows: [QuarantineTableRow] {
        vm.maintenanceStore.quarantineEntries.map { entry in
            QuarantineTableRow(
                entry: entry,
                reasonText: localizedReason(for: entry),
                removedSummary: removedSummary(entry.removedItems),
                sortDate: entry.date ?? .distantPast
            )
        }
    }

    private var filteredRows: [QuarantineTableRow] {
        let needle = trimmedSearch
        let filtered = needle.isEmpty
            ? allRows
            : allRows.filter {
                $0.name.localizedCaseInsensitiveContains(needle)
                    || $0.removedSummary.localizedCaseInsensitiveContains(needle)
                    || $0.reasonText.localizedCaseInsensitiveContains(needle)
            }
        return filtered.sorted(using: sortOrder)
    }

    var body: some View {
        let quarantineDir = quarantinePath
        let report = vm.maintenanceStore.lastRepairReport
        let duplicates = report?.duplicates ?? []
        let reviewItems = report?.reviewItems ?? []
        let rows = filteredRows
        let isCompletelyEmpty = allRows.isEmpty && duplicates.isEmpty && reviewItems.isEmpty

        VStack(spacing: 0) {
            PageHeader(icon: "tray.full.fill", title: localization.L(L10n.Quarantine.title),
                       subtitle: localization.L(L10n.Quarantine.subtitleShort)) {
                AdaptiveLabels { HStack(spacing: AppDesign.Spacing.sm) { actions(quarantineDir) } }
            }
            .padding(.horizontal, AppDesign.Spacing.xl)
            .padding(.vertical, AppDesign.Spacing.md)
            Divider()

            noteAndSearchBar(showSearch: !allRows.isEmpty)
            Divider()

            if let result = vm.maintenanceStore.quarantineMessage {
                statusMessageBanner(result)
                Divider()
            }

            if !duplicates.isEmpty || !reviewItems.isEmpty {
                advisoryStrip(duplicates: duplicates, reviewItems: reviewItems)
                Divider()
            }

            if isCompletelyEmpty {
                ContentUnavailableView(
                    localization.L(L10n.Quarantine.noQuarantine),
                    systemImage: "tray"
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if rows.isEmpty && !trimmedSearch.isEmpty {
                ContentUnavailableView {
                    Label(localization.L(L10n.Discovery.noMatch), systemImage: "magnifyingglass")
                } actions: {
                    Button(localization.L(L10n.Discovery.clearSearch)) { searchText = "" }
                        .buttonStyle(.bordered)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if !rows.isEmpty {
                QuarantineTableView(
                    localization: localization,
                    rows: rows,
                    selection: $selection,
                    sortOrder: $sortOrder,
                    onReveal: revealEntryInFinder
                )
            } else {
                Spacer(minLength: 0)
            }

            if !allRows.isEmpty {
                statusBar(shownCount: rows.count)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppDesign.Color.windowBg)
        .confirmationDialog(
            localization.L(L10n.Quarantine.emptyConfirmTitle),
            isPresented: $showEmptyConfirmation,
            titleVisibility: .visible
        ) {
            Button(localization.L(L10n.Quarantine.emptyTrash), role: .destructive) {
                emptyToMacTrash()
            }
            Button(localization.L(L10n.Profiles.cancel), role: .cancel) {}
        } message: {
            Text(localization.L(L10n.Quarantine.emptyConfirmMessage))
        }
    }

    // MARK: - Header Actions & Search

    @ViewBuilder
    private func actions(_ quarantineDir: String?) -> some View {
        Button(action: { vm.refresh() }) {
            Label(localization.L(L10n.Quarantine.rescan), systemImage: "arrow.clockwise")
        }
        .buttonStyle(.bordered).focusRing(cornerRadius: 5)
        .controlSize(.small)
        .help(localization.L(L10n.Quarantine.rescan))
        .disabled(vm.scanStore.scanProgress != nil)
        if vm.scanStore.scanProgress != nil {
            ProgressView().controlSize(.small)
        }

        Button(action: openQuarantineFolder) {
            Label(localization.L(L10n.Quarantine.openFolder), systemImage: "folder.fill")
        }
        .buttonStyle(.bordered).focusRing(cornerRadius: 5)
        .controlSize(.small)
        .help(localization.L(L10n.Quarantine.openFolder))
        .disabled(quarantineDir == nil)

        Button(role: .destructive, action: { showEmptyConfirmation = true }) {
            Label(localization.L(L10n.Quarantine.emptyTrash), systemImage: "trash.fill")
        }
        .buttonStyle(.bordered).focusRing(cornerRadius: 5)
        .controlSize(.small)
        .help(localization.L(L10n.Quarantine.emptyTrash))
        .disabled(quarantineDir == nil)
    }

    private func noteAndSearchBar(showSearch: Bool) -> some View {
        VStack(alignment: .leading, spacing: AppDesign.Spacing.xs) {
            Label(localization.L(L10n.Quarantine.subtitle), systemImage: "info.circle.fill")
                .font(AppDesign.Font.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if showSearch {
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
            }
        }
        .padding(.horizontal, AppDesign.Spacing.xl)
        .padding(.vertical, AppDesign.Spacing.sm)
    }

    // MARK: - Banners & Status Bar

    private func statusMessageBanner(_ result: QuarantineMessage) -> some View {
        HStack(spacing: 8) {
            Image(systemName: result.isError ? "xmark.octagon.fill" : "checkmark.circle.fill")
                .foregroundStyle(result.isError ? AppDesign.Color.error : AppDesign.Color.success)
            Text(result.text)
                .font(.callout)
            Spacer()
        }
        .padding(.horizontal, AppDesign.Spacing.xl)
        .padding(.vertical, AppDesign.Spacing.sm)
        .background(.bar)
    }

    private func advisoryStrip(duplicates: [ModFolderRepairer.Duplicate],
                               reviewItems: [ModFolderRepairer.Item]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            if !duplicates.isEmpty {
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(duplicates.prefix(20).enumerated()), id: \.offset) { _, dup in
                            HStack(spacing: 8) {
                                Text(dup.uniqueId).font(.caption.monospaced())
                                Text("\(dup.enabledFolder) ⇄ \(dup.disabledFolder)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(.top, 4)
                } label: {
                    Label(String(format: localization.L(L10n.Quarantine.duplicatesFound), Int64(duplicates.count)),
                          systemImage: "exclamationmark.triangle.fill")
                        .font(.callout)
                        .foregroundStyle(AppDesign.Color.warning)
                }
            }

            if !reviewItems.isEmpty {
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(reviewItems, id: \.relativePath) { item in
                            HStack {
                                Text(item.relativePath)
                                    .font(.caption.monospaced())
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                Spacer()
                                Button {
                                    let full = URL(fileURLWithPath: vm.gameDir)
                                        .appendingPathComponent("Mods")
                                        .appendingPathComponent(item.relativePath)
                                    NSWorkspace.shared.activateFileViewerSelecting([full])
                                } label: {
                                    Image(systemName: "folder")
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                                .iconHelp(localization.L(L10n.ModInstall.revealInFinder))
                            }
                        }
                    }
                    .padding(.top, 4)
                } label: {
                    Label(localization.L(L10n.Quarantine.reviewTitle),
                          systemImage: "folder.badge.questionmark")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, AppDesign.Spacing.xl)
        .padding(.vertical, AppDesign.Spacing.sm)
        .background(.bar)
    }

    private func statusBar(shownCount: Int) -> some View {
        VStack(spacing: 0) {
            Divider()
            HStack {
                Text(String(format: localization.L(L10n.Quarantine.itemsQuarantined), Int64(shownCount)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                Spacer()
            }
            .padding(.horizontal, AppDesign.Spacing.xl)
            .padding(.vertical, AppDesign.Spacing.xs)
        }
        .background(.bar)
    }

    // MARK: - Formatting & Actions

    private func localizedReason(for entry: ModTrash.QuarantineEntry) -> String {
        // Tous les motifs distincts, dans l'ordre du rapport : l'ancienne vue
        // les listait tous, une entrée peut en cumuler plusieurs.
        var seen = Set<ModFolderRepairer.Item.Kind>()
        let kinds = entry.kinds.filter { seen.insert($0).inserted }
        if !kinds.isEmpty {
            return kinds.map { $0.localizedLabel(localization.L) }.joined(separator: ", ")
        }
        if let inferred = Self.inferKind(from: entry) {
            return inferred.localizedLabel(localization.L)
        }
        return localization.L(L10n.Quarantine.tileQuarantined)
    }

    private static func inferKind(from entry: ModTrash.QuarantineEntry) -> ModFolderRepairer.Item.Kind? {
        let lowerReasons = entry.reasons.joined(separator: " ").lowercased()
        if lowerReasons.contains("appledouble") { return .appleDouble }
        if lowerReasons.contains("metadata") || lowerReasons.contains(".ds_store") { return .osJunkFile }
        if lowerReasons.contains("os junk folder") || lowerReasons.contains("__macosx") { return .osJunkFolder }
        if lowerReasons.contains("empty") { return .emptyFolder }
        if lowerReasons.contains("nested") { return .nestedMods }
        if lowerReasons.contains("manifest") || lowerReasons.contains("orphan") { return .orphanFolder }

        if entry.name == ".DS_Store" || entry.name == "Thumbs.db" || entry.name == "desktop.ini" {
            return .osJunkFile
        }
        if entry.name.hasPrefix("._") { return .appleDouble }
        if !entry.removedItems.isEmpty,
           entry.removedItems.allSatisfy({ $0.hasSuffix(".DS_Store") || $0.hasSuffix("Thumbs.db") }) {
            return .osJunkFile
        }
        return nil
    }

    private func removedSummary(_ items: [String]) -> String {
        guard !items.isEmpty else { return "" }
        let shown = items.prefix(3).joined(separator: ", ")
        guard items.count > 3 else { return shown }
        return shown + " " + String(format: localization.L(L10n.Quarantine.andNMore), items.count - 3)
    }

    private var quarantinePath: String? {
        guard !vm.gameDir.isEmpty else { return nil }
        let gameDirURL = URL(fileURLWithPath: vm.gameDir).resolvingSymlinksInPath()
        guard let entries = try? FileManager.default.contentsOfDirectory(atPath: gameDirURL.path) else { return nil }
        if let reported = vm.maintenanceStore.lastRepairReport?.trashPath,
           FileManager.default.fileExists(atPath: reported) {
            let reportedURL = URL(fileURLWithPath: reported).resolvingSymlinksInPath()
            if reportedURL.lastPathComponent.hasPrefix("_Trash_"),
               reportedURL.path.hasPrefix(gameDirURL.path + "/") {
                return reported
            }
        }
        guard let newest = entries.filter({ $0.hasPrefix("_Trash_") }).sorted().last else { return nil }
        return (vm.gameDir as NSString).appendingPathComponent(newest)
    }

    private func openQuarantineFolder() {
        guard let path = quarantinePath else { return }
        NSWorkspace.shared.open(URL(fileURLWithPath: path))
    }

    private func revealEntryInFinder(_ entry: ModTrash.QuarantineEntry) {
        guard !vm.gameDir.isEmpty else { return }
        let url = URL(fileURLWithPath: vm.gameDir)
            .appendingPathComponent(entry.folder)
            .appendingPathComponent(entry.name)
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    private func emptyToMacTrash() {
        let model = self.vm
        guard !model.gameDir.isEmpty else { return }
        let fm = FileManager.default
        let gameDirURL = URL(fileURLWithPath: model.gameDir).resolvingSymlinksInPath()
        guard let entries = try? fm.contentsOfDirectory(atPath: gameDirURL.path) else { return }
        let trashURLs = entries
            .filter { $0.hasPrefix("_Trash_") }
            .map { gameDirURL.appendingPathComponent($0) }

        guard !trashURLs.isEmpty else {
            model.maintenanceStore.setQuarantineMessage(.init(text: localization.L(L10n.Quarantine.noQuarantine), isError: false))
            return
        }

        NSWorkspace.shared.recycle(trashURLs, completionHandler: { _, error in
            DispatchQueue.main.async {
                if let error = error {
                    model.maintenanceStore.setQuarantineMessage(.init(text: error.localizedDescription, isError: true))
                } else {
                    model.maintenanceStore.setQuarantineMessage(.init(text: localization.L(L10n.Quarantine.emptied), isError: false))
                    model.maintenanceStore.setRepairReport(nil)
                }
                model.refreshTrash()
            }
        })
    }
}
