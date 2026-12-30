import SwiftUI

struct ProfileDiagnosticsView: View {
    enum Focus: Hashable { case preview, translation, configs }

    struct Request: Identifiable {
        let profile: ModProfile
        let focus: Focus?
        var id: UUID { profile.id }
    }

    private struct Comparison: Equatable {
        let mod: ModItem
        let other: ModProfile
    }

    var viewModel: StarHubTHViewModel
    @ObservedObject var localization: LocalizationStore
    let profile: ModProfile
    @Binding var isPresented: Bool
    let onOpenTranslation: (String) -> Void
    var focus: Focus?

    @State private var missing: [MissingProfileMod] = []
    @State private var gaps: [ProfileDependencyGap] = []
    @State private var translation: ProfileTranslationSummary?
    @State private var configs = ProfileConfigOverview(storedFolders: [], installed: [])
    @State private var preview: ProfileApplyPreview?
    @State private var comparison: Comparison?
    @State private var loads = 0

    var body: some View {
        ZStack {
            content
                .opacity(comparison == nil ? 1 : 0)
                .allowsHitTesting(comparison == nil)
                .disabled(comparison != nil)
                .accessibilityHidden(comparison != nil)
            if let comparison {
                ProfileConfigCompareView(
                    vm: viewModel,
                    localization: localization,
                    mod: comparison.mod,
                    other: comparison.other,
                    isPresented: Binding(get: { true }, set: { if !$0 { self.comparison = nil } }),
                    embedded: true
                )
                .background(AppDesign.Color.windowBg)
            }
        }
        .frame(width: 600, height: 480)
        .onAppear { reload() }
        .onChange(of: viewModel.scanStore.mods.count) { _, _ in reload() }
        .onChange(of: viewModel.modProfiles) { _, _ in reload() }
        .onChange(of: viewModel.profileTranslationSummaries) { _, _ in reload() }
        .onChange(of: viewModel.scanStore.scanProgress == nil) { _, _ in reload() }
    }

    private var content: some View {
        VStack(spacing: 0) {
            HStack {
                Text(String(format: localization.L(L10n.Profiles.diagnosticTitle), profile.name))
                    .font(.headline)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)

            Divider()

            ScrollViewReader { proxy in
                Form {
                    if !missing.isEmpty {
                        // Note seulement quand des mods manquent vraiment : la feuille
                        // s'ouvre aussi depuis la couverture française d'un profil sain.
                        Section {
                            ForEach(missing) { mod in missingRow(mod) }
                        } header: {
                            Text(localization.L(L10n.Profiles.sectionMissing))
                        } footer: {
                            Text(localization.L(L10n.Profiles.missingNote) + " " + localization.L(L10n.Profiles.missingRestoreNote))
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }

                    if !gaps.isEmpty {
                        Section(localization.L(L10n.Profiles.sectionDependencies)) {
                            ForEach(gaps) { gap in gapRow(gap) }
                        }
                    }

                    if let preview {
                        Section(localization.L(L10n.ProfilePreview.section)) {
                            ProfilePreviewSection(
                                localization: localization,
                                preview: preview,
                                isScanning: viewModel.scanStore.scanProgress != nil
                            )
                        }
                        .id(Focus.preview)
                    }

                    translationSection

                    if configs.total > 0 {
                        Section(localization.L(L10n.Profiles.sectionConfigs)) {
                            ProfileConfigsSection(
                                viewModel: viewModel,
                                localization: localization,
                                profile: profile,
                                overview: configs
                            ) { mod, other in
                                comparison = Comparison(mod: mod, other: other)
                            }
                        }
                        .id(Focus.configs)
                    }
                }
                .formStyle(.grouped)
                .task(id: loads) {
                    guard loads == 1, let focus else { return }
                    await Task.yield()
                    proxy.scrollTo(focus, anchor: .top)
                }
            }

            Divider()

            HStack {
                Spacer()
                Button(localization.L(L10n.Main.ok)) { isPresented = false }
                    .buttonStyle(.borderedProminent)
                    .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
    }

    private func reload() {
        let current = viewModel.modProfiles.first { $0.id == profile.id } ?? profile
        missing = viewModel.missingMods(in: current)
        gaps = ProfileDiagnostics.dependencyGaps(in: current, installedMods: viewModel.scanStore.mods.flattenedMods)
        translation = viewModel.translationSummary(for: current)
        configs = ProfileConfigOverview.load(profileId: current.id, installed: viewModel.scanStore.mods.flattenedMods)
        preview = ProfileApplyPreview.make(
            applying: current,
            to: viewModel.mods,
            verdicts: viewModel.modConflictVerdicts,
            candidates: viewModel.conflictCandidates
        )
        loads += 1
    }

    // MARK: - Translation Section

    @ViewBuilder
    private var translationSection: some View {
        if translation == nil, viewModel.isMeasuringProfileTranslation {
            Section(localization.L(L10n.Profiles.sectionTranslation)) {
                HStack(spacing: 8) {
                    ProgressView().controlSize(.small)
                    Text(localization.L(L10n.Profiles.translationMeasuring))
                        .foregroundStyle(.secondary)
                }
            }
            .id(Focus.translation)
        } else if let summary = translation, !summary.isEmpty {
            Section {
                Text(String(format: localization.L(L10n.Profiles.translationSummary),
                            Int64(summary.translatedKeys), Int64(summary.totalKeys),
                            summary.displayPercent,
                            Int64(summary.translatableCount),
                            Int64(summary.fullyTranslatedCount)))
                    .monospacedDigit()

                if summary.pending.isEmpty {
                    Label(localization.L(L10n.Profiles.translationAllDone), systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(summary.pending) { mod in translationRow(mod) }
                }
            } header: {
                Text(localization.L(L10n.Profiles.sectionTranslation))
            } footer: {
                Text(localization.L(L10n.Profiles.translationNote))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .id(Focus.translation)
        }
    }

    private func translationRow(_ mod: ProfileModTranslation) -> some View {
        LabeledContent {
            HStack(spacing: 10) {
                Text("\(mod.displayPercent)%")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)

                Button(localization.L(L10n.Profiles.translationOpen)) {
                    onOpenTranslation(mod.folderName)
                    isPresented = false
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        } label: {
            Text(mod.name)
            Text(String(format: localization.L(L10n.Profiles.translationRowCounts),
                        Int64(mod.translated), Int64(mod.total), Int64(mod.missingCount)))
                .font(.caption)
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
    }

    // MARK: - Dependency Gap Row

    private func gapRow(_ gap: ProfileDependencyGap) -> some View {
        LabeledContent {
            if gap.isInstalled {
                if viewModel.isApplyingProfile {
                    ProgressView().controlSize(.small)
                } else {
                    Button(localization.L(L10n.Profiles.addToProfile)) {
                        viewModel.addModToProfile(id: profile.id, uniqueId: gap.uniqueId)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            } else {
                Label(localization.L(L10n.Profiles.dependencyNotInstalled),
                      systemImage: AppDesign.Status.warning.symbol)
                    .font(.callout)
                    .foregroundStyle(AppDesign.Color.warning)
            }
        } label: {
            Text(gap.displayName)
            Text(String(format: localization.L(L10n.Profiles.requiredByCount),
                        Int64(gap.requiredBy.count),
                        gap.requiredBy.prefix(3).joined(separator: ", ")))
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
    }

    // MARK: - Missing Mod Row

    private func missingRow(_ mod: MissingProfileMod) -> some View {
        LabeledContent {
            if mod.isBundledWithSmapi {
                Text(localization.L(L10n.Profiles.missingBundled))
                    .font(.callout)
                    .foregroundStyle(.secondary)
            } else {
                HStack(spacing: 8) {
                    if mod.hasBackup {
                        Button(localization.L(L10n.Profiles.missingRestore)) {
                            viewModel.restoreMissingModFromBackup(uniqueId: mod.uniqueId)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    if let nexusId = mod.nexusModId, let id = Int(nexusId) {
                        Button(localization.L(L10n.ModInstall.depDownload)) {
                            viewModel.downloadModFromNexus(nexusId: id)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .disabled(viewModel.isDownloadingFromNexus || viewModel.nexusDirectDownloadUnavailable)
                        .help(viewModel.nexusDirectDownloadUnavailable ? localization.L(L10n.Mods.premiumOnlyHint) : "")
                    } else if !mod.hasBackup {
                        Text(localization.L(L10n.Profiles.missingUnknown))
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        } label: {
            Text(mod.displayName)
            Text(mod.uniqueId)
                .font(.caption.monospaced())
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
        }
    }
}
