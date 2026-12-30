import SwiftUI

/// Health, stamina, and farmer skill experience editor (native macOS grouped Form sections).
struct SaveEditorStatsSections: View {
    @ObservedObject var localization: LocalizationStore
    let save: SaveGameInfo
    @Binding var draft: SaveFarmerDraft

    var body: some View {
        Section(localization.L(L10n.Saves.characterStats)) {
            if save.health != nil {
                LabeledContent(localization.L(L10n.Saves.currentHealth)) {
                    TextField("", text: $draft.health)
                        .labelsHidden()
                        .textFieldStyle(.roundedBorder)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 120)
                }
            }
            LabeledContent(localization.L(L10n.Saves.maxHealth)) {
                TextField("", text: $draft.maxHealth)
                    .labelsHidden()
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 120)
            }
            if save.stamina != nil {
                LabeledContent(localization.L(L10n.Saves.currentStamina)) {
                    TextField("", text: $draft.stamina)
                        .labelsHidden()
                        .textFieldStyle(.roundedBorder)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 120)
                }
            }
            LabeledContent(localization.L(L10n.Saves.maxStamina)) {
                TextField("", text: $draft.maxStamina)
                    .labelsHidden()
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 120)
            }
        }
        if !save.skills.isEmpty {
            Section {
                ForEach(save.skills.indices, id: \.self) { index in
                    LabeledContent(localization.L(SaveSkills.nameKeys[index])) {
                        HStack(spacing: 10) {
                            TextField("", text: $draft.experience[index])
                                .labelsHidden()
                                .textFieldStyle(.roundedBorder)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 100)
                            Text(String(format: localization.L(L10n.Saves.skillLevelFormat), level(at: index)))
                                .font(.callout.monospacedDigit())
                                .foregroundStyle(.secondary)
                                .frame(minWidth: 52, alignment: .trailing)
                        }
                    }
                }
            } header: {
                Text(localization.L(L10n.Saves.skillsSection))
            } footer: {
                Text(localization.L(L10n.Saves.skillsHelp))
            }
        }
    }

    private func level(at index: Int) -> Int {
        let skill = save.skills[index]
        guard let points = Int(draft.experience[index].trimmingCharacters(in: .whitespaces)),
              points != skill.experience else { return skill.level }
        let derived = SaveSkills.level(forExperience: max(points, 0))
        return skill.level > 10 && derived == 10 ? skill.level : derived
    }
}
