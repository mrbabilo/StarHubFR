import SwiftUI

/// Finder-style expandable table for config backups grouped by date.
struct ModConfigBackupsByDateTable: View {
    @ObservedObject var localization: LocalizationStore
    let backups: [ModConfigBackup]
    let visibleItems: (ModConfigBackup) -> [ModConfigBackupItem]
    @Binding var expandedBackupId: UUID?
    @Binding var selectedItemIds: Set<UUID>
    let onToggleExpand: (ModConfigBackup) -> Void
    let onDelete: (ModConfigBackup) -> Void

    @State private var selection: Set<String> = []

    private struct DateTableRow: Identifiable {
        enum Kind {
            case backup(ModConfigBackup)
            case item(ModConfigBackup, ModConfigBackupItem)
        }
        let id: String
        let kind: Kind

        static func backup(_ b: ModConfigBackup) -> Self {
            Self(id: "b:\(b.id.uuidString)", kind: .backup(b))
        }
        static func item(_ b: ModConfigBackup, _ i: ModConfigBackupItem) -> Self {
            Self(id: "i:\(b.id.uuidString):\(i.id.uuidString)", kind: .item(b, i))
        }
    }

    var body: some View {
        let backupById = Dictionary(backups.map { ("b:\($0.id.uuidString)", $0) }, uniquingKeysWith: { first, _ in first })

        Table(of: DateTableRow.self, selection: $selection) {
            TableColumn(localization.L(L10n.Mods.tableName)) { row in
                switch row.kind {
                case .backup(let backup):
                    HStack(spacing: 7) {
                        Image(systemName: "archivebox")
                            .foregroundStyle(.tint)
                            .frame(width: 16, alignment: .center)
                        Text(backup.formattedDate)
                            .font(AppDesign.Font.body(.medium))
                            .monospacedDigit()
                    }
                case .item(_, let item):
                    Toggle(isOn: Binding(
                        get: { selectedItemIds.contains(item.id) },
                        set: { isOn in
                            if isOn { selectedItemIds.insert(item.id) }
                            else { selectedItemIds.remove(item.id) }
                        }
                    )) {
                        Text(item.modDisplayName)
                            .font(AppDesign.Font.body)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                    .toggleStyle(.checkbox)
                    .disabled(item.configOnly == nil)
                    .help(item.modDisplayName)
                }
            }
            .width(min: 180, ideal: 260)

            TableColumn(localization.L(L10n.Mods.tableType)) { row in
                switch row.kind {
                case .backup(let backup):
                    Text("\(String(format: localization.L(L10n.ModConfigBackups.filesCount), backup.totalFiles)) · \(backup.formattedSize)")
                        .font(AppDesign.Font.footnote)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .lineLimit(1)
                case .item(_, let item):
                    let subtitle = item.parentFolderName.map {
                        "\(item.files.joined(separator: ", ")) — \(String(format: localization.L(L10n.ModConfigBackups.partOfGroup), $0))"
                    } ?? item.files.joined(separator: ", ")
                    Text(subtitle)
                        .font(AppDesign.Font.monoIconXS)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .help(subtitle)
                }
            }
            .width(min: 140, ideal: 230)

            TableColumn("") { row in
                if case .backup(let backup) = row.kind {
                    HStack {
                        Spacer(minLength: 0)
                        Button(role: .destructive) {
                            onDelete(backup)
                        } label: {
                            Image(systemName: "trash")
                                .foregroundStyle(AppDesign.Color.error)
                        }
                        .buttonStyle(.borderless)
                        .iconHelp(localization.L(L10n.ModConfigBackups.deleteBackup))
                    }
                }
            }
            .width(min: 36, ideal: 44, max: 52)
        } rows: {
            ForEach(backups) { backup in
                DisclosureTableRow(DateTableRow.backup(backup), isExpanded: Binding(
                    get: { expandedBackupId == backup.id },
                    set: { isOpen in
                        if isOpen != (expandedBackupId == backup.id) {
                            onToggleExpand(backup)
                        }
                    }
                )) {
                    ForEach(visibleItems(backup)) { item in
                        TableRow(DateTableRow.item(backup, item))
                    }
                }
            }
        }
        .contextMenu(forSelectionType: String.self) { ids in
            if ids.count == 1, let id = ids.first, let backup = backupById[id] {
                let isOpen = expandedBackupId == backup.id
                Button(localization.L(isOpen ? L10n.Main.collapse : L10n.Main.expand)) {
                    onToggleExpand(backup)
                }
                Divider()
                Button(localization.L(L10n.ModConfigBackups.deleteBackup), role: .destructive) {
                    onDelete(backup)
                }
            }
        } primaryAction: { ids in
            guard ids.count == 1, let id = ids.first, let backup = backupById[id] else { return }
            onToggleExpand(backup)
        }
    }
}
