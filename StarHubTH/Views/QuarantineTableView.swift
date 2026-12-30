import SwiftUI

struct QuarantineTableRow: Identifiable {
    let entry: ModTrash.QuarantineEntry
    let reasonText: String
    let removedSummary: String
    let sortDate: Date

    var id: String { entry.id }
    var name: String { entry.name }
}

/// Native Finder-style sortable table for quarantined items on disk.
struct QuarantineTableView: View {
    @ObservedObject var localization: LocalizationStore
    let rows: [QuarantineTableRow]
    @Binding var selection: Set<String>
    @Binding var sortOrder: [KeyPathComparator<QuarantineTableRow>]
    let onReveal: (ModTrash.QuarantineEntry) -> Void

    var body: some View {
        let byId = Dictionary(rows.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

        Table(rows, selection: $selection, sortOrder: $sortOrder) {
            TableColumn(localization.L(L10n.Mods.tableName), value: \.name) { row in
                HStack(spacing: 8) {
                    Image(systemName: row.entry.removedItems.isEmpty ? "doc" : "folder")
                        .foregroundStyle(.secondary)
                        .frame(width: 16, alignment: .center)

                    Text(row.name)
                        .font(.body)
                        .lineLimit(1)
                        .truncationMode(.middle)

                    if !row.removedSummary.isEmpty {
                        Text(row.removedSummary)
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                .help(row.removedSummary.isEmpty ? row.name : "\(row.name) — \(row.removedSummary)")
            }
            .width(min: 200, ideal: 340)

            TableColumn(localization.L(L10n.Quarantine.colReason), value: \.reasonText) { row in
                Text(row.reasonText)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .help(row.reasonText)
            }
            .width(min: 110, ideal: 170)

            TableColumn(localization.L(L10n.Quarantine.colDate), value: \.sortDate) { row in
                Text(row.entry.date.map { DateFormatter.localizedString(from: $0, dateStyle: .short, timeStyle: .short) }
                     ?? row.entry.folder)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .width(min: 110, ideal: 145)
        }
        .contextMenu(forSelectionType: String.self) { ids in
            if ids.count == 1, let id = ids.first, let row = byId[id] {
                Button(localization.L(L10n.ModInstall.revealInFinder)) {
                    onReveal(row.entry)
                }
            }
        } primaryAction: { ids in
            guard ids.count == 1, let id = ids.first, let row = byId[id] else { return }
            onReveal(row.entry)
        }
    }
}

extension ModFolderRepairer.Item.Kind {
    func localizedLabel(_ translate: (String) -> String) -> String {
        switch self {
        case .osJunkFile:   return translate(L10n.Quarantine.reasonOSJunkFile)
        case .osJunkFolder: return translate(L10n.Quarantine.reasonOSJunkDir)
        case .appleDouble:  return translate(L10n.Quarantine.reasonAppleDouble)
        case .emptyFolder:  return translate(L10n.Quarantine.reasonEmptyFolder)
        case .orphanFolder: return translate(L10n.Quarantine.reasonOrphanDir)
        case .nestedMods:   return translate(L10n.Quarantine.reasonNestedMods)
        }
    }
}
