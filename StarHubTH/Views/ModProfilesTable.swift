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
        let byId = Dictionary(uniqueKeysWithValues: entries.map { ($0.id, $0) })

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
                        Button {
                            viewModel.remedy(anomaly, for: row.profile)
                        } label: {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(AppDesign.Color.warning)
                        }
                        .buttonStyle(.borderless)
                        .disabled(viewModel.isApplyingProfile)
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
