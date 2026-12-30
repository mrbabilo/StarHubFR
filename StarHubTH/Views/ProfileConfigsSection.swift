import SwiftUI

struct ProfileConfigsSection: View {
    var viewModel: StarHubTHViewModel
    @ObservedObject var localization: LocalizationStore
    let profile: ModProfile
    let overview: ProfileConfigOverview
    let onCompare: (ModItem, ModProfile) -> Void

    var body: some View {
        if overview.total > 0 {
            let installed = Dictionary(viewModel.mods.flattenedMods.map { ($0.folderName, $0) },
                                       uniquingKeysWith: { first, _ in first })
            let others = viewModel.modProfiles.filter { $0.id != viewModel.activeProfileId }
            Text(String(format: localization.L(L10n.Profiles.configStored), Int64(overview.total)))
                .font(.callout)
                .foregroundStyle(.secondary)
            ForEach(overview.rows) { row in
                configRow(row, mod: installed[row.folderName], others: others)
            }
        }
    }

    private func configRow(_ row: ProfileConfigOverview.Row, mod: ModItem?, others: [ModProfile]) -> some View {
        LabeledContent {
            if let mod {
                compareControl(mod, others: others)
            }
        } label: {
            Text(row.name)
            if !row.isInstalled {
                Label(localization.L(L10n.Profiles.configOrphanRow), systemImage: AppDesign.Status.warning.symbol)
                    .font(.caption)
                    .foregroundStyle(AppDesign.Color.warning)
            }
        }
    }

    @ViewBuilder
    private func compareControl(_ mod: ModItem, others: [ModProfile]) -> some View {
        let managed = viewModel.isProfileConfigManaged(mod)
        Group {
            if profile.id != viewModel.activeProfileId {
                Button(localization.L(L10n.Profiles.configCompareActive)) { onCompare(mod, profile) }
            } else {
                Menu(localization.L(L10n.Mods.profileConfigCompare)) {
                    ForEach(others) { other in
                        Button(other.name) { onCompare(mod, other) }
                    }
                }
                .fixedSize()
                .disabled(others.isEmpty)
            }
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .disabled(!managed)
        .help(managed ? "" : localization.L(L10n.Profiles.configCompareUnmanaged))
    }
}
