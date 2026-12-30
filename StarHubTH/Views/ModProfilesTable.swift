import SwiftUI

struct ProfileTableEntry: Identifiable {
    let profile: ModProfile
    let isActive: Bool
    let modCount: Int
    let issueCount: Int
    let configCount: Int
    let hasOrphanConfigs: Bool
    let translation: ProfileTranslationSummary?

    var id: UUID { profile.id }
    var name: String { profile.name }
    var activeRank: Int { isActive ? 0 : 1 }
}

/// Native Finder-style sortable `Table` for mod profiles.
struct ModProfilesTable: View {
    var viewModel: StarHubTHViewModel
    @ObservedObject var localization: LocalizationStore
    let entries: [ProfileTableEntry]
    @Binding var selection: Set<UUID>
    @Binding var sortOrder: [KeyPathComparator<ProfileTableEntry>]
    let onManage: (ModProfile) -> Void
    let onOpenSheet: (ModProfile, ProfileDiagnosticsView.Focus?) -> Void
    let contextActions: (ProfileTableEntry) -> AnyView

    var body: some View {
        let byId = Dictionary(entries.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

        Table(entries, selection: $selection, sortOrder: $sortOrder) {
            TableColumn(localization.L(L10n.Mods.tableEnabled), value: \.activeRank) { row in
                Group {
                    if viewModel.applyingProfileId == row.id {
                        ProgressView().controlSize(.mini)
                    } else if row.isActive {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(AppDesign.Color.installed)
                            .help(localization.L(L10n.Profiles.active))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .width(min: 44, ideal: 52, max: 64)

            TableColumn(localization.L(L10n.Mods.tableName), value: \.name) { row in
                HStack(spacing: 6) {
                    Text(row.profile.name)
                        .font(.body.weight(row.isActive ? .semibold : .regular))
                        .lineLimit(1)
                        .truncationMode(.middle)
                    if let anomaly = viewModel.profileAnomaly(for: row.profile) {
                        // Le remède peut déplacer des dossiers de mods : le clic ouvre
                        // un menu qui nomme l'anomalie et l'action, jamais le remède direct.
                        let text = anomaly.textKeys
                        Menu {
                            Section(localization.L(text.label)) {
                                Button(localization.L(text.action)) {
                                    viewModel.remedy(anomaly, for: row.profile)
                                }
                                .disabled(viewModel.isApplyingProfile)
                            }
                        } label: {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(AppDesign.Color.warning)
                        }
                        .menuStyle(.borderlessButton)
                        .menuIndicator(.hidden)
                        .fixedSize()
                        // Cible 18×18 : le glyphe nu rendrait `.help` muet.
                        .frame(width: 18, height: 18)
                        .contentShape(.rect)
                        .help(localization.L(text.label) + " — " + localization.L(text.help))
                        .accessibilityLabel(localization.L(text.label))
                    }
                }
                .help(row.profile.name)
            }
            .width(min: 160, ideal: 260)

            TableColumn(localization.L(L10n.Profiles.colMods), value: \.modCount) { row in
                Button {
                    onOpenSheet(row.profile, .preview)
                } label: {
                    Text("\(row.modCount)")
                        .monospacedDigit()
                        .foregroundStyle(.primary)
                }
                .buttonStyle(.plain)
                .pointingHandCursor()
                .help(localization.L(L10n.ProfilePreview.columnHelp))
            }
            .width(min: 54, ideal: 74)

            TableColumn(localization.L(L10n.Profiles.colIssues), value: \.issueCount) { row in
                Button {
                    onOpenSheet(row.profile, nil)
                } label: {
                    HStack(spacing: 4) {
                        if row.issueCount > 0 {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.caption2)
                                .foregroundStyle(AppDesign.Color.warning)
                        }
                        Text("\(row.issueCount)")
                            .monospacedDigit()
                            .foregroundStyle(row.issueCount > 0 ? AppDesign.Color.warning : .secondary)
                    }
                }
                .buttonStyle(.plain)
                .pointingHandCursor()
            }
            .width(min: 54, ideal: 74)

            TableColumn(localization.L(L10n.Profiles.colConfigs)) { row in
                Button {
                    onOpenSheet(row.profile, .configs)
                } label: {
                    Text(row.configCount > 0 ? "\(row.configCount)" : "—")
                        .monospacedDigit()
                        .foregroundStyle(row.hasOrphanConfigs ? AppDesign.Color.warning : .secondary)
                }
                .buttonStyle(.plain)
                .disabled(row.configCount == 0)
                .pointingHandCursor()
            }
            .width(min: 54, ideal: 74)

            TableColumn(localization.L(L10n.Mods.diffTab)) { row in
                if let summary = row.translation, !summary.isEmpty {
                    Text("\(summary.displayPercent)%")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                } else if viewModel.isMeasuringProfileTranslation {
                    ProgressView().controlSize(.mini)
                } else {
                    Text("—").foregroundStyle(.secondary)
                }
            }
            .width(min: 58, ideal: 74)
        }
        .contextMenu(forSelectionType: UUID.self) { ids in
            if ids.count == 1, let id = ids.first, let row = byId[id] {
                if let anomaly = viewModel.profileAnomaly(for: row.profile) {
                    Button(localization.L(anomaly.textKeys.action)) {
                        viewModel.remedy(anomaly, for: row.profile)
                    }
                    .disabled(viewModel.isApplyingProfile)
                    Divider()
                }
                if !row.isActive {
                    Button(localization.L(L10n.Profiles.activate)) {
                        viewModel.applyProfile(id: row.id)
                    }
                    .disabled(viewModel.isApplyingProfile)
                }
                Button(localization.L(L10n.Profiles.manageMods)) {
                    onManage(row.profile)
                }
                .disabled(viewModel.isApplyingProfile)
                Divider()
                contextActions(row)
            }
        } primaryAction: { ids in
            guard ids.count == 1, let id = ids.first, let row = byId[id] else { return }
            onOpenSheet(row.profile, .preview)
        }
    }
}

extension ProfileAnomaly {
    /// Clés du libellé, de l'action et de l'aide (reprises de l'ancien `ProfileRow`).
    var textKeys: (label: String, action: String, help: String) {
        switch self {
        case .interruptedApply:
            (L10n.ProfileAnomaly.interrupted, L10n.ProfileAnomaly.interruptedAction, L10n.ProfileAnomaly.interruptedHelp)
        case .incompletelyApplied:
            (L10n.ProfileAnomaly.incomplete, L10n.ProfileAnomaly.incompleteAction, L10n.ProfileAnomaly.incompleteHelp)
        case .configsDesynced:
            (L10n.ProfileAnomaly.desync, L10n.ProfileAnomaly.desyncAction, L10n.ProfileAnomaly.desyncHelp)
        }
    }
}
