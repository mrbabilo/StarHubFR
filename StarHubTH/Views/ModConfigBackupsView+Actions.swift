import SwiftUI

/// Actions and formatting helpers for `ModConfigBackupsView`, split out to keep
/// each view file under the convention size limit.
extension ModConfigBackupsView {
    func reload() {
        Task { backups = await Task.detached(priority: .userInitiated) { ModConfigBackupManager.shared.loadBackups() }.value }
    }

    func toggleExpand(_ backup: ModConfigBackup) {
        if expandedBackupId == backup.id {
            expandedBackupId = nil
            selectedItemIds = []
        } else {
            expandedBackupId = backup.id
            selectedItemIds = Set(backup.items.filter { $0.modFolderName == modFilter }.map(\.id))
        }
    }

    func createBackup() {
        guard !isBusy, createDisabledReason == nil else { return }
        isBusy = true
        let model = vm, gameDir = model.gameDir, mods = model.enabledMods
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let manager = ModConfigBackupManager.shared
                _ = try manager.createBackup(gameDir: gameDir, mods: mods)
                let deletedCount = manager.cleanupOldBackups(), fetched = manager.loadBackups()
                DispatchQueue.main.async {
                    self.backups = fetched
                    self.isBusy = false
                    if deletedCount > 0 && self.confirmation == nil {
                        self.confirmation = .cleanup(String(format: self.localization.L(L10n.ModConfigBackups.cleanupComplete), deletedCount))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.isBusy = false
                    self.vm.alertStore.show(self.localizedMessage(for: error, genericKey: L10n.ModConfigBackups.backupFailed))
                }
            }
        }
    }

    func localizedMessage(for error: Error, genericKey: String) -> String {
        if let backupError = error as? ModConfigBackupManager.BackupError {
            switch backupError {
            case .gameDirEmpty: return localization.L(L10n.ModConfigBackups.noGameDir)
            case .noEnabledMods: return localization.L(L10n.ModConfigBackups.noEnabledMods)
            case .nothingToBackUp: return localization.L(L10n.ModConfigBackups.nothingToBackUp)
            }
        }
        return String(format: localization.L(genericKey), error.localizedDescription)
    }

    func restoreReportMessage(_ report: ModConfigRestoreReport) -> String {
        if report.isComplete { return localization.L(L10n.ModConfigBackups.backupRestored) }
        var lines: [String] = []
        if report.filesWritten == 0 {
            lines.append(localization.L(L10n.ModConfigBackups.restoreReportNothing))
        } else {
            lines.append(String(format: localization.L(L10n.ModConfigBackups.restoreReportWritten),
                                Int64(report.filesWritten), Int64(report.modsRestored)))
        }
        if !report.skippedMods.isEmpty {
            lines.append(String(format: localization.L(L10n.ModConfigBackups.restoreReportSkippedMods),
                                report.skippedMods.joined(separator: ", ")))
        }
        if !report.skippedFiles.isEmpty {
            lines.append(String(format: localization.L(L10n.ModConfigBackups.restoreReportSkippedFiles),
                                report.skippedFiles.joined(separator: ", ")))
        }
        return lines.joined(separator: "\n\n")
    }

    func currentConfigURL(_ folder: String) -> URL? {
        let model = vm
        return model.scanStore.mods.flattenedMods.first { $0.folderName == folder }.map {
            ProfileConfigStore.configURL(modsPath: (model.gameDir as NSString).appendingPathComponent("Mods"),
                                         physicalFolderName: $0.physicalFolderName)
        }
    }

    func restoreWarning(_ items: [ModConfigBackupItem]) -> String {
        let lines = items.prefix(8).map { "• \($0.modDisplayName)" } + (items.count > 8 ? ["…"] : [])
        let model = vm
        let active = ConfigRestoreWhileRunning.activeNames(items, mods: model.scanStore.mods,
                                                           gameRunning: model.isGameRunning())
        let running = active.isEmpty ? "" : String(
            format: localization.L(L10n.ModConfigBackups.restoreGameRunning),
            active.joined(separator: ", ")) + "\n\n"
        return running + localization.L(L10n.ModConfigBackups.restoreWarningCreateBackup) + "\n\n"
            + localization.L(L10n.ModConfigBackups.restoreFiles) + "\n" + lines.joined(separator: "\n")
    }

    func performRestore(_ backup: ModConfigBackup, _ selected: [ModConfigBackupItem]) {
        guard !selected.isEmpty else { return }
        isBusy = true
        let model = vm, gameDir = model.gameDir, currentMods = model.scanStore.mods
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let report = try ModConfigBackupManager.shared.restoreBackup(
                    gameDir: gameDir, backup: backup, selectedItems: selected, currentMods: currentMods
                )
                let fetched = ModConfigBackupManager.shared.loadBackups()
                DispatchQueue.main.async {
                    self.backups = fetched
                    self.isBusy = false
                    model.alertStore.show(self.restoreReportMessage(report))
                    model.log(self.restoreReportMessage(report), level: report.isComplete ? .info : .warning)
                    model.rescanKeybindsAfterConfigWrite()
                }
            } catch {
                DispatchQueue.main.async {
                    self.isBusy = false
                    model.alertStore.show(self.localizedMessage(for: error, genericKey: L10n.ModConfigBackups.restoreFailed))
                }
            }
        }
    }

    func askDelete(_ backup: ModConfigBackup) {
        let modsRoot = (vm.gameDir as NSString).appendingPathComponent("Mods")
        Task {
            let files = await Task.detached(priority: .userInitiated) {
                ConfigBackupSoleCopy.files(in: backup) {
                    FileManager.default.fileExists(atPath: (modsRoot as NSString).appendingPathComponent($0))
                }
            }.value
            confirmation = .delete(backup, soleCopy: files)
        }
    }

    func soleCopyMessage(_ files: [String]) -> String {
        let shown = files.prefix(8).joined(separator: ", ")
        let more = files.count > 8 ? " " + String(format: localization.L(L10n.Logs.healthAndMore), Int64(files.count - 8)) : ""
        return String(format: localization.L(L10n.ModInstall.deleteSoleCopy), shown + more)
    }

    func performDelete(_ backup: ModConfigBackup) {
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let manager = ModConfigBackupManager.shared
                try manager.trashBackup(backup)
                let fetched = manager.loadBackups()
                DispatchQueue.main.async {
                    self.backups = fetched
                    if self.expandedBackupId == backup.id {
                        self.expandedBackupId = nil
                        self.selectedItemIds = []
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    self.vm.alertStore.show(self.localizedMessage(for: error, genericKey: L10n.ModConfigBackups.deleteFailed))
                }
            }
        }
    }
}
