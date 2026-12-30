import SwiftUI
#if canImport(AppKit)
import AppKit
#endif

// MARK: - Editor View

private enum SaveEditorConfirmation {
    case deleteSave
}

struct SaveEditorView: View {
    @Bindable var vm: StarHubTHViewModel
    @ObservedObject var localization: LocalizationStore
    @Bindable var session: SaveEditSession
    let save: SaveGameInfo
    @Binding var currentTab: SidebarDestination
    /// Fermer la page ; `then` ne s'exécute que si elle se ferme vraiment
    /// (la garde « modifications non enregistrées » est celle de `SaveDetailView`).
    let onClose: (_ then: (() -> Void)?) -> Void

    static let marriableNPCs: [String] = [
        "Abigail", "Alex", "Elliott", "Emily", "Harvey",
        "Haley", "Leah", "Maru", "Penny", "Sam",
        "Sebastian", "Shane"
    ]

    @State private var iconPath: String
    @State private var confirmation: SaveEditorConfirmation?

    private let heroDayLine: String
    private let heroFarmName: String
    private let farmHelp: String

    let availableTags = ["", "⭐", "🏆", "🧪", "❤️", "💎", "📅"]

    let presetIcons: [(String, String, String)] = [
        ("preset:person", "person.crop.circle.fill", L10n.Saves.avatarPresetDefault),
        ("preset:star",   "star.fill",               L10n.Saves.avatarPresetStar),
        ("preset:leaf",   "leaf.fill",               L10n.Saves.avatarPresetLeaf),
        ("preset:heart",  "heart.fill",              L10n.Saves.avatarPresetHeart),
        ("preset:cat",    "cat.fill",                L10n.Saves.avatarPresetCat),
        ("preset:dog",    "dog.fill",                L10n.Saves.avatarPresetDog),
        ("preset:hare",   "hare.fill",               L10n.Saves.avatarPresetHare),
        ("preset:ant",    "ant.fill",                L10n.Saves.avatarPresetAnt),
    ]

    init(vm: StarHubTHViewModel, localization: LocalizationStore, session: SaveEditSession,
         currentTab: Binding<SidebarDestination>, onClose: @escaping (_ then: (() -> Void)?) -> Void) {
        self.onClose = onClose
        _currentTab = currentTab
        self.localization = localization
        self.vm = vm
        self.session = session
        let save = session.save
        self.save = save
        let note = vm.getNote(for: save.folderName)
        _iconPath = State(initialValue: note.customIconPath ?? "")

        let displayName = SaveFarmNameResolver.resolve(save, resolver: localization)
        let dayLine = save.farmDayLine(format: localization.L(L10n.Saves.yearDayFormat),
                                       localizedSeason: localization.L(save.seasonName))
        self.heroDayLine = dayLine
        self.heroFarmName = displayName
        self.farmHelp = SaveFarmNameResolver.heroHelp(for: save, resolver: localization)
    }

    var body: some View {
        Form {
            // MARK: Summary Header
            Section {
                HStack(spacing: 14) {
                    if !SaveHeroPortrait.prefersCustomIcon(iconPath) {
                        EquatableView(content: SaveFarmerAvatar(
                            isFemale: save.isFemale,
                            hairStyle: save.hairStyle,
                            hairColor: SaveFarmerPalette.hairColor(from: save.hairColor),
                            skinIndex: save.skinIndex,
                            size: 60
                        ))
                    } else {
                        SaveAvatarViewLocal(iconPath: iconPath, size: 60)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(save.playerName)
                            .font(.title2.weight(.semibold))
                            .lineLimit(1)
                        HStack(spacing: 6) {
                            Text(heroDayLine)
                            Text("·")
                                .foregroundStyle(.tertiary)
                            Text(heroFarmName)
                                .lineLimit(1)
                                .truncationMode(.tail)
                        }
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    }

                    Spacer(minLength: 12)

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(SaveRow.moneyText(save.money))
                            .font(.headline.monospacedDigit())
                        Text(String(format: localization.L(L10n.Saves.labelValue), localization.L(L10n.Saves.totalMoneyEarned), SaveRow.moneyText(save.totalMoneyEarned)))
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }

                    EquatableView(content: SaveFarmGlyph(
                        whichFarm: save.whichFarm,
                        size: CGSize(width: 56, height: 54)
                    ))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .help(farmHelp)

                    Button { onClose(nil) } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: AppDesign.Icon.sm))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain).focusRing()
                    // Cible 18×18 : le glyphe nu rendrait `.help` muet (a11y §7).
                    .frame(width: 18, height: 18)
                    .contentShape(.rect)
                    .iconHelp(localization.L(L10n.Saves.cancel))
                }
                .padding(.vertical, 4)
            }

            // MARK: Avatar Section
            Section(localization.L(L10n.Saves.avatarSection)) {
                SplitRow {
                    HStack(spacing: 12) {
                        SaveAvatarViewLocal(iconPath: iconPath, size: 44)
                        LazyVGrid(columns: Array(repeating: GridItem(.fixed(28), spacing: 6), count: 8), spacing: 6) {
                            ForEach(presetIcons, id: \.0) { (key, sfName, label) in
                                Button {
                                    iconPath = key
                                    SaveNotesStore.shared.setNote(for: save.folderName,
                                        tag: session.noteTag, note: session.noteText, customIconPath: key)
                                } label: {
                                    ZStack {
                                        Circle()
                                            .fill(iconPath == key ? Color.accentColor.opacity(0.2) : Color.secondary.opacity(0.1))
                                            .frame(width: 28, height: 28)
                                        Image(systemName: sfName)
                                            .font(.caption)
                                            .foregroundStyle(iconPath == key ? Color.accentColor : Color.secondary)
                                    }
                                }
                                .buttonStyle(.plain)
                                .help(localization.L(label))
                            }
                        }
                    }
                } trailing: {
                    AdaptiveLabels {
                        HStack(spacing: 6) {
                            Button {
                                vm.selectCustomAvatar(forSave: save.folderName) { path in
                                    iconPath = path
                                }
                            } label: {
                                Label(localization.L(L10n.Saves.avatarPickFile), systemImage: "photo")
                            }
                            .controlSize(.small)
                            .help(localization.L(L10n.Saves.avatarPickFile))

                            if !iconPath.isEmpty {
                                Button {
                                    iconPath = ""
                                    SaveNotesStore.shared.setNote(for: save.folderName,
                                        tag: session.noteTag, note: session.noteText, customIconPath: nil)
                                } label: {
                                    Label(localization.L(L10n.Saves.avatarReset), systemImage: "arrow.uturn.backward")
                                }
                                .controlSize(.small)
                                .help(localization.L(L10n.Saves.avatarReset))
                            }
                        }
                    }
                }
            }

            // MARK: Notes
            Section(localization.L(L10n.Saves.notes)) {
                Picker(localization.L(L10n.Saves.tag), selection: $session.noteTag) {
                    ForEach(availableTags, id: \.self) { tag in
                        Text(tag.isEmpty ? localization.L(L10n.Saves.tagNone) : tag).tag(tag)
                    }
                }
                .pickerStyle(.menu)

                LabeledContent(localization.L(L10n.Saves.saveNote)) {
                    TextField("", text: $session.noteText)
                        .labelsHidden()
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 320)
                }
            }

            // MARK: Character Info
            Section(localization.L(L10n.Saves.characterInfo)) {
                LabeledContent(localization.L(L10n.Saves.characterName)) {
                    TextField("", text: $session.draft.name)
                        .labelsHidden()
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 240)
                }
                LabeledContent(localization.L(L10n.Saves.farmName)) {
                    TextField("", text: $session.draft.farmName)
                        .labelsHidden()
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 240)
                }
                LabeledContent(localization.L(L10n.Saves.favoriteThing)) {
                    TextField("", text: $session.draft.favoriteThing)
                        .labelsHidden()
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 240)
                }
            }

            // MARK: Relationship
            Section(localization.L(L10n.Saves.relationshipSection)) {
                Picker(localization.L(L10n.Saves.spouseLabel), selection: $session.draft.spouse) {
                    Text(localization.L(L10n.Saves.spouseNone)).tag("")
                    ForEach(SaveEditorView.marriableNPCs, id: \.self) { npc in
                        Text(npc).tag(npc)
                    }
                }
                .pickerStyle(.menu)

                if !save.spouse.isEmpty && session.draft.spouse != save.spouse {
                    Label(localization.L(L10n.Saves.spouseWarning), systemImage: "exclamationmark.triangle")
                        .font(.callout)
                        .foregroundStyle(.orange)
                }
            }

            // MARK: Resources
            Section(localization.L(L10n.Saves.resources)) {
                numericRow(localization.L(L10n.Saves.money), text: $session.draft.money)
                numericRow(localization.L(L10n.Saves.totalMoneyEarned), text: $session.draft.totalMoneyEarned)
                numericRow(localization.L(L10n.Saves.casinoCoins), text: $session.draft.clubCoins)
                numericRow(localization.L(L10n.Saves.goldenWalnuts), text: $session.draft.goldenWalnuts)
                numericRow(localization.L(L10n.Saves.qiGems), text: $session.draft.qiGems)
            }

            // MARK: Health, Stamina & Skills
            SaveEditorStatsSections(localization: localization, save: save, draft: $session.draft)

            // MARK: Backpack Inventory
            SaveEditorInventorySection(session: session, localization: localization)

            // MARK: Save Management
            Section(localization.L(L10n.Saves.saveManagement)) {
                SplitRow {
                    AdaptiveLabels {
                        HStack(spacing: 8) {
                            Button { vm.openSaveInFinder(info: save) } label: {
                                Label(localization.L(L10n.Saves.openFolder), systemImage: "folder")
                            }
                            .help(localization.L(L10n.Saves.openFolder))

                            Button {
                                // La feuille de duplication ne s'arme qu'une fois la page
                                // fermée : « Annuler » sur l'alerte d'abandon ne la laisse pas en attente.
                                onClose { [vm, save] in vm.saveToDuplicate = save }
                            } label: {
                                Label(localization.L(L10n.Saves.duplicate), systemImage: "doc.on.doc")
                            }
                            .help(localization.L(L10n.Saves.duplicate))
                        }
                    }
                } trailing: {
                    AdaptiveLabels {
                        Button(role: .destructive) {
                            confirmation = .deleteSave
                        } label: {
                            Label(localization.L(L10n.Saves.deleteSave), systemImage: "trash")
                        }
                        .disabled(vm.isSaveOperationRunning)
                        .help(localization.L(L10n.Saves.deleteSave))
                    }
                }
            }
        }
        .formStyle(.grouped)
        .alert(editorConfirmationTitle,
               isPresented: Binding(get: { confirmation != nil },
                                    set: { if !$0 { confirmation = nil } }),
               presenting: confirmation) { pending in
            switch pending {
            case .deleteSave:
                Button(localization.L(L10n.Saves.deleteSave), role: .destructive) {
                    Task { await vm.deleteSave(info: save) }
                }
            }
            Button(localization.L(L10n.Saves.cancel), role: .cancel) {}
        } message: { pending in
            switch pending {
            case .deleteSave: Text(localization.L(L10n.Saves.confirmDeleteSaveMsg))
            }
        }
    }

    private func numericRow(_ title: String, text: Binding<String>) -> some View {
        LabeledContent(title) {
            TextField("", text: text)
                .labelsHidden()
                .textFieldStyle(.roundedBorder)
                .multilineTextAlignment(.trailing)
                .frame(width: 140)
        }
    }

    private var editorConfirmationTitle: String {
        switch confirmation {
        case .deleteSave: return localization.L(L10n.Saves.confirmDeleteSave)
        case nil: return ""
        }
    }
}
