import SwiftUI

struct ProfilePreviewSection: View {
    @ObservedObject var localization: LocalizationStore
    let preview: ProfileApplyPreview
    let isScanning: Bool

    var body: some View {
        if isScanning {
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text(localization.L(L10n.ProfilePreview.scanning))
                    .foregroundStyle(.secondary)
            }
        } else if preview.isEmpty {
            Label(localization.L(L10n.ProfilePreview.nothing), systemImage: "checkmark.circle.fill")
                .foregroundStyle(.secondary)
        } else {
            // L'aperçu ne bouge rien : le dire avant la liste des déplacements.
            Text(localization.L(L10n.ProfilePreview.readOnly))
                .font(.callout)
                .foregroundStyle(.secondary)
            moveGroup(localization.plural(L10n.ProfilePreview.toEnable, preview.toEnable.count),
                      preview.toEnable)
            moveGroup(localization.plural(L10n.ProfilePreview.toDisable, preview.toDisable.count),
                      preview.toDisable)
            if !preview.conflicts.isEmpty {
                conflicts
            }
        }
    }

    @ViewBuilder
    private func moveGroup(_ title: String, _ moves: [ProfileApplyPlan.Move]) -> some View {
        if !moves.isEmpty {
            DisclosureGroup(title) {
                ForEach(moves, id: \.source) { move in
                    Text(move.modName)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
        }
    }

    private var conflicts: some View {
        DisclosureGroup {
            ForEach(preview.conflicts, id: \.self) { pair in
                Text("\(pair.first) ↔ \(pair.second)")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
        } label: {
            Label(localization.plural(L10n.ProfilePreview.conflicts, preview.conflicts.count),
                  systemImage: AppDesign.Status.warning.symbol)
                .foregroundStyle(AppDesign.Color.warning)
        }
    }
}
