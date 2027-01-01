// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "StarHubTHCore",
    platforms: [.macOS(.v14)], // matches Info.plist's LSMinimumSystemVersion
    products: [
        .library(name: "StarHubTHCore", targets: ["StarHubTHCore"]),
    ],
    targets: [
        .target(
            name: "StarHubTHCore",
            path: "StarHubTH",
            sources: [
                "ModItem.swift",
                "UDKey.swift",
                "ModConfigBackup.swift",
                "ModConfigBackupManager.swift",
                "DictionaryExtensions.swift",
                "ZipModInfo.swift",
                "NexusCategory.swift",
                "ModInstallBackup.swift",
                "ModInstallBackupManager.swift",
                "ModZipInstaller.swift",
                "BackupTrash.swift",
                "ModZipInstaller+FlatRoot.swift",
                "ModZipStructure.swift",
                "ModFolderRepairer.swift",
                "ModFolderRepairer+Report.swift",
                "SaveManager.swift",
                "SaveGameInfo.swift",
                "Models/SidebarDestination.swift",
                "Models/ProbeOptions.swift",
                "Models/SidebarOrder.swift",
                "Models/CommandPaletteSearch.swift",
                "Models/FolderRescanPolicy.swift",
                "Models/InventoryItem.swift",
                "Models/ItemQuality.swift",
                "Models/NxmLink.swift",
                "Models/NexusDownloadQueue.swift",
                "Models/NexusDownloadAPI.swift",
                "Models/NexusFileDownload.swift",
                "Models/NexusRequestBuilder.swift",
                "Models/NexusModStats.swift",
                "Models/NexusEndorsement.swift",
                "Models/SmapiInstallerLimits.swift",
                "Models/ChildProcessEnvironment.swift",
                "Models/SmapiInstallerInvocation.swift",
                "Models/SmapiInstallMarker.swift",
                "Models/SmapiVersionEvidence.swift",
                "Models/SteamLoginUsers.swift",
                "Models/GameDirLocator.swift",
                "Models/OnboardingStep.swift",
                "Models/RequestEpoch.swift",
                "Models/NexusRateLimitGate.swift",
                "Models/NexusQuota.swift",
                "Models/NexusAccount.swift",
                "Models/NexusModSearch.swift",
                "Models/NexusModDetailV2.swift",
                "Models/NexusTranslationLinks.swift",
                "Models/FrenchTranslationSweep.swift",
                "Models/TranslationHitVerdicts.swift",
                "Models/NexusSearchError.swift",
                "Models/DiscoveryState.swift",
                "Models/ModCatalog.swift",
                "Models/InstalledTranslation.swift",
                "Models/InstalledTranslationStore.swift",
                "Models/TranslationLinkConfirmation.swift",
                "Models/TranslationDuplicateGuard.swift",
                "Models/TranslationDuplicatePrompt.swift",
                "Models/TranslationLinkManifest.swift",
                "Models/TranslationLinkProposal.swift",
                "Models/ManifestlessArchive.swift",
                "Models/ManifestlessArchive+Locale.swift",
                "Models/ArchivePaths.swift",
                "Models/NexusArchiveName.swift",
                "Models/ManifestlessInstaller.swift",
                "Models/ManifestVersionPatcher.swift",
                "Models/DescriptionBlockParser.swift",
                "Models/DescriptionInlineMarkdown.swift",
                "Models/CompatibilityNote.swift",
                "Models/ContentPatcherConflicts.swift",
                "Models/ModConflictVerdicts.swift",
                "Models/KnownIncompatibilities.swift",
                "Models/PureBinarySave.swift",
                "Models/PureBinarySave+File.swift",
                "Models/PerformanceOverlap.swift",
                "Models/ProbeJSON.swift",
                "Models/ProbeSessions.swift",
                "Models/ProbeScene.swift",
                "Models/ProbeHarmonyMap.swift",
                "Models/ProbeFiles.swift",
                "Models/ProbeInventory.swift",
                "Models/ProbeSegments.swift",
                "Models/ProbeComparableMinutes.swift",
                "Models/ProbeComparison.swift",
                "Models/ProbeComparisonScope.swift",
                "Models/ProbeMetricResult.swift",
                "Models/ProbeMetricComparison.swift",
                "Models/ProbeComparisonQuality.swift",
                "Models/ProbeMemoryTrend.swift",
                "Models/ProbePerformanceSummary.swift",
                "Models/ProbePerformanceSnapshot.swift",
                "Models/ProbeImpactPresentation.swift",
                "Models/ProbeSessionsIndex.swift",
                "Models/ProbeInventoryDiff.swift",
                "Models/ProbeCosts.swift",
                "Models/ProbeMeasurements.swift",
                "Models/GuidedPlan.swift",
                "Models/GuidedPilotPlan.swift",
                "Models/GuidedPilotVerdict.swift",
                "Models/GuidedPilotStateStore.swift",
                "Stores/GuidedPilotRunner.swift",
                "Stores/GuidedPilotRuntime.swift",
                "Models/GuidedPilotProbeReads.swift",
                "Models/GuidedPilotSaveChoice.swift",
                "Models/GuidedPilotProgress.swift",
                "Models/BenchmarkPlan.swift",
                "Models/BenchmarkSnapshot.swift",
                "Models/BenchmarkVerdict.swift",
                "Models/BenchmarkSides.swift",
                "Models/GuidedMeasurements.swift",
                "Models/GuidedProtocol.swift",
                "Models/ProbeAnalysis.swift",
                "Models/ProbePerformance.swift",
                "Models/ProbeComparisonChart.swift",
                "Models/ProbePerformanceActions.swift",
                "Models/UltraSmoothMeasureSetting.swift",
                "Models/ProbePerformanceActions+Undo.swift",
                "Models/ProbeOverlaps.swift",
                "Models/ProbeLoadRecord.swift",
                "Models/SmapiUserConfig.swift",
                "Models/ProbeLoadOrder.swift",
                "Models/ProbeLoadBreakdown.swift",
                "Models/ProbeLoadComparison.swift",
                "Models/ModImpactSample.swift",
                "Models/ModImpactHistory.swift",
                "Models/ModImpact.swift",
                "Models/ModImpactFormat.swift",
                "Models/GmcmCapture.swift",
                "Models/GmcmModOptions+Layout.swift",
                "Models/GmcmModOptions+Defaults.swift",
                "Models/GmcmCaptureArchive.swift",
                "Models/GmcmConfigMerge.swift",
                "Models/ModConflictVerdictsStore.swift",
                "Models/ModGridCardValues.swift",
                "Models/ModDetailPager.swift",
                "Models/ModListKeyStep.swift",
                "Models/ModListSelection.swift",
                "Models/ModGroups.swift",
                "Models/KeybindFamilyFile.swift",
                "Models/ModGroupSections.swift",
                "Models/KeyboardShortcutCatalog.swift",
                "Models/TextScale.swift",
                "Models/CompatibilityResolution.swift",
                "Models/ModDetailCache.swift",
                "Models/ModDetailState.swift",
                "Models/ModDetailRefresh.swift",
                "Models/NexusModIdentity.swift",
                "Models/UpdateCheckPolicy.swift",
                "Models/AppReleaseCheck.swift",
                "Models/InstallReport.swift",
                "Models/ModDependencyParser.swift",
                "Models/DependencyTree.swift",
                "Models/SmapiLogDiagnostics.swift",
                "Models/SmapiWarningDigest.swift",
                "Models/LogNoise.swift",
                "Models/LogBudget.swift",
                "Models/SmapiHealthFold.swift",
                "Models/ModErrorHistory.swift",
                "Models/ModErrorHistoryStore.swift",
                "Models/ModAnomaly.swift",
                "Models/ModHealthChecklist.swift",
                "Models/ModProblemKinds.swift",
                "Models/ModCompatibility.swift",
                "Models/ModCompatibilityStore.swift",
                "Models/ModPlatformWarnings.swift",
                "Models/ModConfigWriteGuard.swift",
                "Models/ModRemovalPurge.swift",
                "Models/ModFolderRename.swift",
                "Models/ModFolderBulkMove.swift",
                "Models/ModTrash.swift",
                "Models/ModTrashSelection.swift",
                "Models/ModTrash+Quarantine.swift",
                "Models/SettingsSectionOrder.swift",
                "Models/NexusArchiveStore.swift",
                "Models/NexusArchiveGroups.swift",
                "Models/ConfigLabelResolver.swift",
                "Models/MaintenanceInventory.swift",
                "Models/MaintenanceDiskReader.swift",
                "Models/MaintenanceState.swift",
                "Models/PathoschildCompatibilityList.swift",
                "Models/PathoschildNexusIndex.swift",
                "Models/MissingDependencies.swift",
                "Models/DependencyVersionCheck.swift",
                "Extensions/SmapiUniqueId.swift",
                "Models/ModDuplicateIndex.swift",
                "Models/ManifestJSON.swift",
                "Models/BisectionEvidence.swift",
                "Models/BisectionSession.swift",
                "Models/DiagnosticsStripStatus.swift",
                "Models/BisectionSnapshot.swift",
                "Models/ModFocusResolver.swift",
                "Models/TabChangePlan.swift",
                "Models/NavigationHistory.swift",
                "Models/DetailArrival.swift",
                "Models/TranslationDiffCache.swift",
                "Models/LogEntry.swift",
                "Models/SmapiLogParser.swift",
                "Models/LoggedOnceError.swift",
                "Models/StardropiumMemoryReport.swift",
                "Models/ContentPatcherPacks.swift",
                "Models/ContentPatcherLoadTargets.swift",
                "Models/ConfigMenuCoverage.swift",
                "Models/SloOptimizerConfig.swift",
                "Models/SloDiagnosticContract.swift",
                "Models/PerformanceDiagnosticKind.swift",
                "Models/DiagnosticModToggle.swift",
                "Models/SloDiagnosticTransaction.swift",
                "Models/SloDiagnosticLog.swift",
                "Models/SloDiagnosticReport.swift",
                "Models/SloDiagnosticSources.swift",
                "Models/SloDiagnosticExclusion.swift",
                "Models/SloDiagnosticPresentation.swift",
                "Stores/SloDiagnosticSessionStore.swift",
                "Stores/SloDiagnosticSessionStore+Completion.swift",
                "Models/DroppedContentRecognizer.swift",
                "Models/TranslationBackupFinder.swift",
                "Models/TranslationTokens.swift",
                "Models/I18nFileDecoder.swift",
                "Models/I18nOutline.swift",
                "Models/UpdateKeyDelta.swift",
                "Models/UpdateCount.swift",
                "Models/UpdateCheckVerdict.swift",
                "Models/PendingModUpdates.swift",
                "Models/KeyRenameMatcher.swift",
                "Models/ModUpdateKeyDeltaStore.swift",
                "Models/RenameReport.swift",
                "Models/I18nLenientParser.swift",
                "Models/I18nLocaleResolver.swift",
                "Models/TranslationCoverage.swift",
                "Models/TranslationDiffGroups.swift",
                "Models/TranslationFreshness.swift",
                "Models/TranslationBaseline.swift",
                "Models/TranslationBatchPlanner.swift",
                "Models/TranslationBaselineRules.swift",
                "NexusUpdateChecker.swift",
                "Models/NexusUpdateConsolidation.swift",
                "Models/NexusFallbackCheck.swift",
                "Models/NexusPageState.swift",
                "Models/NexusPageStateStore.swift",
                "Models/NexusResume.swift",
                "Models/NexusUpdateCheck.swift",
                "Models/NexusCategoryResolver.swift",
                "Models/NexusDownloadFlow.swift",
                "Models/NexusUpdateGroups.swift",
                "Models/NexusInstallIdRecording.swift",
                "Models/NexusIdLearning.swift",
                "Models/ModVersionAnchor.swift",
                "Models/ModVersionAnchorRules.swift",
                "Models/AffirmedUpdates.swift",
                "Models/ModFolderCollision.swift",
                "Models/ManifestRepair.swift",
                "Models/ModVersionAnchorStore.swift",
                "Models/InstalledModRegistry.swift",
                "SmapiUpdateClient.swift",
                "Models/SmapiUpdateRequest.swift",
                "Models/SmapiUpdateResponse.swift",
                "Models/SmapiVerdicts.swift",
                "Models/ManifestFields.swift",
                "Models/ManifestVersionReader.swift",
                "Models/SaveTree.swift",
                "Models/OSJunk.swift",
                "Models/PreservedModData.swift",
                "Models/ModFileFingerprint.swift",
                "Models/NexusFileManifest.swift",
                "Models/NexusLegacyFileManifest.swift",
                "Models/AuthorFileIndex.swift",
                "Models/UpdateFileTriage.swift",
                "Models/LegacyFileCleanup.swift",
                "Models/ModHistory.swift",
                "Models/NexusFileManifestFetcher.swift",
                "Models/NexusArchiveIntegrity.swift",
                "Models/UpdateTriageSession.swift",
                "Models/LegacyCleanupSession.swift",
                "Models/ModHistoryRecorder.swift",
                "Models/TranslationOriginalsRebase.swift",
                "Models/SmapiBlacklist.swift",
                "Models/SmapiLocalMetadata.swift",
                "Models/SmapiBlacklistScan.swift",
                "Models/ModsFolderSizer.swift",
                "Models/FolderArchive.swift",
                "Stores/FolderArchiveStore.swift",
                "Models/LastUpdateAge.swift",
                "Models/FavoriteResolution.swift",
                "Models/BlacklistResolution.swift",
                "Models/ModDependencyStatus.swift",
                "Models/DependencyFix.swift",
                "Models/ModSetOperations.swift",
                "Models/ArchiveDropRefusal.swift",
                "Models/CoreModStatus.swift",
                "Models/ModListFilters.swift",
                "Models/XMLEntities.swift",
                "L10n.swift",
                "L10n+SaveDetail.swift",
                "L10nResolver.swift",
                "AppDesignCore.swift",
                "ContrastChecker.swift",
                "Models/OrderedJSONWriter.swift",
                "Models/TranslationTokenCheck.swift",
                "Models/TranslationComponentResolver.swift",
                "Models/TranslationDocument.swift",
                "Models/TranslationFileStore.swift",
                "Models/TranslationWaiver.swift",
                "Models/LzxdBitstream.swift",
                "Models/LzxdWindow.swift",
                "Models/LzxdTree.swift",
                "Models/LzxdDecoder.swift",
                "Models/XnbContainer.swift",
                "Models/XnbStringDictionaryReader.swift",
                "Models/XnbSchema.swift",
                "Models/XnbTypedReader.swift",
                "Models/XnbSchemas+Objects.swift",
                "Models/XnbSchemas+Families.swift",
                "Models/GameCatalog.swift",
                "Models/GameCatalog+Families.swift",
                "Models/ItemSpriteRules.swift",
                "Models/XnbTexture.swift",
                "Models/PngTexture.swift",
                "Models/ItemIconSheets.swift",
                "Models/ItemIconMemory.swift",
                "Models/ContentPatcherObjects.swift",
                "Models/ContentPatcherTokens.swift",
                "Models/ContentPatcherObjects+Creation.swift",
                "Models/ContentPatcherPackFile.swift",
                "Models/ModObjectsMemory.swift",
                "Models/ModObjectsDiskCache.swift",
                "Models/ItemIconDiskCache.swift",
                "Models/ItemPickerCategory.swift",
                "Models/InventorySort.swift",
                "Models/NewItemXML.swift",
                "Models/GlossaryBuilder.swift",
                "Models/Glossary.swift",
                "Models/GlossaryStore.swift",
                "Models/LocalLLMEndpoint.swift",
                "Models/LocalLLMClient.swift",
                "Models/LocalModelAdvisor.swift",
                "Models/OllamaCapabilities.swift",
                "Models/TranslationLot.swift",
                "Models/TranslationLotPickerScope.swift",
                "Models/TranslationLotImport.swift",
                "Models/TranslationLotMerge.swift",
                "Models/TranslationLotArchive.swift",
                "Models/TokenShield.swift",
                "Models/DeepLClient.swift",
                "Models/TranslationEngine.swift",
                "Models/KeychainSecret.swift",
                "Models/DeepLDesktop.swift",
                "Models/TranslationFragment.swift",
                "Models/FolderDigest.swift",
                "Models/BackupBrowser.swift",
                "Models/ModProfile.swift",
                "Models/ProfileFactory.swift",
                "Models/ProfileDiagnostics.swift",
                "Models/ProfileApplyPlan.swift",
                "Models/ProfileApplyPreview.swift",
                "Models/ActivationHistory.swift",
                "Models/ProfileActivation.swift",
                "Models/ProfileConfigCapture.swift",
                "Models/ProfileRecovery.swift",
                "Models/ModRootResolver.swift",
                "Models/DiscoveryScoping.swift",
                "Models/DisabledModsCleanup.swift",
                "Models/ProfileApplyJournal.swift",
                "Models/GameLaunchGate.swift",
                "Models/ModUpdateSnoozer.swift",
                "Models/ProfileTranslationCoverage.swift",
                "Models/TranslationWorklist.swift",
                "Models/ConfigBackupBrowser.swift",
                "Models/ConfigBackupComparison.swift",
                "Models/TranslationCoverageCache.swift",
                "Models/DownloadProgress.swift",
                "Models/FileRecovery.swift",
                "Models/TranslationRecoveryDiff.swift",
                "Models/ProfileConfigStore.swift",
                "Models/ProfileConfigOverview.swift",
                "Models/ConfigJSONTree.swift",
                "Models/ConfigJSONMerge.swift",
                "Models/ConfigJSONDiff.swift",
                "Models/ContentPackConfigSchema.swift",
                "Models/ContentPackI18n.swift",
                "Models/ConfigEditorModel.swift",
                "Models/GmcmOptions.swift",
                "Models/DotNetMetadata.swift",
                "Models/DotNetAssemblyOptions.swift",
                "Models/HiddenCodeDependencies.swift",
                "Extensions/ModConfigFiles.swift",
                "Models/HomeAttention.swift",
                "Models/HomeAgenda.swift",
                "Models/KeybindGrammar.swift",
                "Models/KeybindFamilyGuess.swift",
                "Models/KeybindScanner.swift",
                "Models/KeybindContexts.swift",
                "Models/KeybindScanner+Annotation.swift",
                "Models/KeybindScanner+Classify.swift",
                "Models/KeybindScanner+Relay.swift",
                "Models/GameControlDefaults.swift",
                "Models/GameControlPreferences.swift",
                "Models/KeybindReportExport.swift",
                "Models/ModlistReport.swift",
                "Models/MacKeyboardGeometry.swift",
                "Models/KeybindDevicePlacement.swift",
                "Models/KeybindOverview.swift",
                "Models/KeybindPlanner.swift",
                "Models/HelpGuide.swift",
                "Models/BugReportLink.swift",
                "Models/KeybindPlanWriter.swift",
                "Models/MacKeyCodeMap.swift",
                "Models/SavePlayerFields.swift",
                "Models/SaveDocument.swift",
                "Models/SaveContents.swift",
                "Models/SaveDocument+Inventory.swift",
                "Models/SaveDocument+Chests.swift",
                "Models/SaveChest.swift",
                "Models/SaveChestListing.swift",
                "Models/SaveDocument+Farmer.swift",
                "Models/PureBinarySave+Editing.swift",
                "Models/SaveSkills.swift",
                "Models/SaveFarmerSheet.swift",
                "Models/SaveHeroPortrait.swift",
                "Models/SaveGameFields.swift",
                "SaveFarmerPalette.swift",
                "SaveFarmNameResolver.swift",
                "Models/HealthIssue.swift",
                "Models/SmapiLogSource.swift",
                "Models/HealthIssueResolver.swift",
                "Models/HealthSuggestion.swift",
                "Models/BackupRetentionSummary.swift",
                "Models/ConfigBackupSoleCopy.swift",
                "Models/ConfigRestoreWhileRunning.swift",
                "Models/ConfigSecretField.swift",
                "Models/AppSupportMigration.swift",
                "Models/AppSupport.swift",
                "Models/DefaultsMigration.swift",
                "Models/FrenchCoveragePass.swift",
                "Models/TranslationTarget.swift",
                "Models/TranslationBatchRun.swift",
                "Models/TranslationAssistFailure.swift",
                "Models/DepositIdentity.swift",
                "Models/TranslationPresence.swift",
                "Models/ModListScoping.swift",
                "Stores/InstalledModRegistryStore.swift",
                "Models/CustomAvatarStaging.swift",
                "Stores/FilePicking.swift",
                "Stores/ImagePicking.swift",
                "Stores/GameEnvironmentStore.swift",
                "Stores/LocalizationStore.swift",
                "Stores/NexusMetadataStore.swift",
                "Stores/SavesStore.swift",
                "Stores/LogStore.swift",
                "Stores/SmapiHealthStore.swift",
                "Stores/ErrorHistoryStore.swift",
                "Stores/DiscoveryStore.swift",
                "Stores/AlertStore.swift",
                "Stores/MaintenanceStore.swift",
                "Stores/ProfileStore.swift",
                "Models/ProfileAnomaly.swift",
                "Stores/TranslationHubStore.swift",
                "Stores/ProfileTranslationStore.swift",
                "Stores/ModUpdateStore.swift",
                "Stores/MissingDependencyStore.swift",
                "Stores/NexusAccountStore.swift",
                "Stores/NexusDownloadStore.swift",
                "Stores/NavigationStore.swift",
                "Stores/SaveEditSession.swift",
                "Stores/SaveEditSession+Slots.swift",
                "Stores/NavigationStore+Settings.swift",
                "Stores/NavigationStore+Backups.swift",
                "Stores/NavigationStore+Segments.swift",
                "Stores/NavigationStore+LeaveGuard.swift",
                "Stores/ScanStore.swift",
                "Models/DetailTab.swift",
                "Models/TranslationDiffFilter.swift",
                "Models/ModScanner.swift",
                "Models/ModFolderTraversal.swift",
                "Models/ModPresence.swift",
                "Models/ProbeBundle.swift",
                "Models/AppExtensions.swift",
                "Models/AuthorRenamedMod.swift",
                "Models/UpdateAlreadyInstalled.swift",
                "Models/ModFolderPaths.swift",
                "Models/TranslationUpdate.swift",
                "Models/DependencyIndex.swift",
                "Models/TogglePlan.swift",
                "Models/DisabledModsMigration.swift",
                "Models/SaveFingerprint.swift",
                "Models/SaveFootprintEntries.swift",
                "Models/SavePausedReactivation.swift",
                "Models/SaveAbsentModsRemoval.swift",
                "Stores/SaveFingerprintPauseStore.swift",
                "Stores/ActivationHistoryStore.swift",
                "Stores/SaveFingerprintScanCache.swift",
                "Stores/SaveAbsentModsStore.swift",
                "Stores/SaveCleanupStore.swift",
                "Stores/ProbePerformanceStore.swift",
                "Stores/ModGroupStore.swift",
                "Stores/KeybindFamilyStore.swift",
                "Stores/KeybindPlanService.swift",
                "Stores/KeybindPlanService+Outcome.swift",
                "Stores/SessionEnvironmentStore.swift",
                "Stores/ContentPatcherLoadIndex.swift",
                "Stores/ModImpactStore.swift",
                "Models/ChangelogExcerpt.swift",
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "PureBinarySaveTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/PureBinarySaveTests"
        ),
        .testTarget(
            name: "ModProblemKindsTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModProblemKindsTests"
        ),
        .testTarget(
            name: "OnboardingStepTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/OnboardingStepTests"
        ),
        .testTarget(
            name: "SmapiBlacklistTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiBlacklistTests"
        ),
        .testTarget(
            name: "ChangelogExcerptTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ChangelogExcerptTests"
        ),
        .testTarget(
            name: "SaveFingerprintTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SaveFingerprintTests"
        ),
        .testTarget(
            name: "PreservedModDataTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/PreservedModDataTests"
        ),
        .testTarget(
            name: "UpdateTriageTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/UpdateTriageTests",
            exclude: ["Fixtures", "make_triage_fixtures.py"]
        ),
        .testTarget(
            name: "LocalizationStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LocalizationStoreTests"
        ),
        .testTarget(
            name: "AlertStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/AlertStoreTests"
        ),
        .testTarget(
            name: "NavigationStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NavigationStoreTests"
        ),
        .testTarget(
            name: "ScanStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ScanStoreTests"
        ),
        .testTarget(
            name: "ModScannerTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModScannerTests"
        ),
        .testTarget(
            name: "ManifestRepairTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ManifestRepairTests"
        ),
        .testTarget(
            name: "DependencyIndexTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DependencyIndexTests"
        ),
        .testTarget(
            name: "TogglePlanTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TogglePlanTests"
        ),
        .testTarget(
            name: "ModDetailStateTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModDetailStateTests"
        ),
        .testTarget(
            name: "ModDetailRefreshTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModDetailRefreshTests"
        ),
        .testTarget(
            name: "NexusModIdentityTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusModIdentityTests"
        ),
        .testTarget(
            name: "NexusMetadataStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusMetadataStoreTests"
        ),
        .testTarget(
            name: "DisabledModsMigrationTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DisabledModsMigrationTests"
        ),
        .testTarget(
            name: "FrenchCoveragePassTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/FrenchCoveragePassTests"
        ),
        .testTarget(
            name: "TranslationTargetTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationTargetTests"
        ),
        .testTarget(
            name: "TranslationBatchRunTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationBatchRunTests"
        ),
        .testTarget(
            name: "DepositIdentityTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DepositIdentityTests"
        ),
        .testTarget(
            name: "TranslationPresenceTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationPresenceTests"
        ),
        .testTarget(
            name: "ModListScopingTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModListScopingTests"
        ),
        .testTarget(
            name: "InstalledModRegistryStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/InstalledModRegistryStoreTests"
        ),
        .testTarget(
            name: "ProfileApplyJournalTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProfileApplyJournalTests"
        ),
        .testTarget(
            name: "ProfileActivationTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProfileActivationTests"
        ),
        .testTarget(
            name: "ProfileConfigCaptureTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProfileConfigCaptureTests"
        ),
        .testTarget(
            name: "ProfileRecoveryTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProfileRecoveryTests"
        ),
        .testTarget(
            name: "ModRootResolverTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModRootResolverTests"
        ),
        .testTarget(
            name: "DiscoveryScopingTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DiscoveryScopingTests"
        ),
        .testTarget(
            name: "DisabledModsCleanupTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DisabledModsCleanupTests"
        ),
        .testTarget(
            name: "GameLaunchGateTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/GameLaunchGateTests"
        ),
        .testTarget(
            name: "ModUpdateSnoozerTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModUpdateSnoozerTests"
        ),
        .testTarget(
            name: "ModFolderCollisionTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModFolderCollisionTests"
        ),
        .testTarget(
            name: "AffirmedUpdatesTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/AffirmedUpdatesTests"
        ),
        .testTarget(
            name: "TranslationWaiverTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationWaiverTests"
        ),
        .testTarget(
            name: "ModCatalogTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModCatalogTests"
        ),
        .testTarget(
            name: "TranslationFileStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationFileStoreTests"
        ),
        .testTarget(
            name: "TranslationDocumentTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationDocumentTests"
        ),
        .testTarget(
            name: "TranslationComponentResolverTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationComponentResolverTests"
        ),
        .testTarget(
            name: "TranslationTokenCheckTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationTokenCheckTests"
        ),
        .testTarget(
            name: "OrderedJSONWriterTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/OrderedJSONWriterTests"
        ),
        .testTarget(
            name: "KeybindTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/KeybindTests"
        ),
        .testTarget(
            name: "HelpGuideTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/HelpGuideTests"
        ),
        .testTarget(
            name: "ModConfigBackupManagerTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModConfigBackupManagerTests"
        ),
        .testTarget(
            name: "ModInstallBackupManagerTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModInstallBackupManagerTests"
        ),
        .testTarget(
            name: "ModZipInstallerTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModZipInstallerTests"
        ),
        .testTarget(
            name: "UpdateKeySnapshotTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/UpdateKeySnapshotTests"
        ),
        .testTarget(
            name: "UpdateKeyDeltaTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/UpdateKeyDeltaTests"
        ),
        .testTarget(
            name: "KeyRenameMatcherTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/KeyRenameMatcherTests"
        ),
        .testTarget(
            name: "ModUpdateKeyDeltaStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModUpdateKeyDeltaStoreTests"
        ),
        .testTarget(
            name: "RenameReportTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/RenameReportTests"
        ),
        .testTarget(
            name: "LastUpdateAgeTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LastUpdateAgeTests"
        ),
        .testTarget(
            name: "ProfileNotesTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProfileNotesTests"
        ),
        .testTarget(
            name: "I18nOutlineTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/I18nOutlineTests"
        ),
        .testTarget(
            name: "I18nDecodingTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/I18nDecodingTests"
        ),
        .testTarget(
            name: "TranslationTokenTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationTokenTests"
        ),
        .testTarget(
            name: "TranslationBackupTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationBackupTests"
        ),
        .testTarget(
            name: "DroppedContentTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DroppedContentTests"
        ),
        .testTarget(
            name: "SmapiInstallerLimitsTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiInstallerLimitsTests"
        ),
        .testTarget(
            name: "SmapiInstallerInvocationTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiInstallerInvocationTests"
        ),

        .testTarget(
            name: "ChildProcessEnvironmentTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ChildProcessEnvironmentTests"
        ),
        .testTarget(
            name: "SmapiInstallMarkerTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiInstallMarkerTests"
        ),
        .testTarget(
            name: "ModFolderRepairerTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModFolderRepairerTests"
        ),
        .testTarget(
            name: "SaveManagerTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SaveManagerTests"
        ),
        .testTarget(
            name: "NexusDownloadTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusDownloadTests"
        ),
        .testTarget(
            name: "NexusDownloadQueueTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusDownloadQueueTests"
        ),
        .testTarget(
            name: "NexusRateLimitTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusRateLimitTests"
        ),
        .testTarget(
            name: "ManifestlessInstallerTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ManifestlessInstallerTests"
        ),
        .testTarget(
            name: "NexusArchiveNameTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusArchiveNameTests"
        ),
        .testTarget(
            name: "ManifestlessArchiveTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ManifestlessArchiveTests"
        ),
        .testTarget(
            name: "InstalledTranslationTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/InstalledTranslationTests"
        ),
        .testTarget(
            name: "NexusModSearchTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusModSearchTests"
        ),
        .testTarget(
            name: "NexusAccountTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusAccountTests"
        ),
        .testTarget(
            name: "NexusQuotaTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusQuotaTests"
        ),
        .testTarget(
            name: "ParseNexusIdTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ParseNexusIdTests"
        ),
        .testTarget(
            name: "ManifestVersionPatcherTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ManifestVersionPatcherTests"
        ),
        .testTarget(
            name: "ModTagTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModTagTests"
        ),
        .testTarget(
            name: "DescriptionBlockTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DescriptionBlockTests"
        ),
        .testTarget(
            name: "CompatibilityNoteTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/CompatibilityNoteTests"
        ),
        .testTarget(
            name: "ContentPatcherConflictsTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ContentPatcherConflictsTests"
        ),
        .testTarget(
            name: "ModConflictVerdictsTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModConflictVerdictsTests"
        ),
        .testTarget(
            name: "PerformanceOverlapTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/PerformanceOverlapTests"
        ),
        .testTarget(
            name: "BenchmarkTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/BenchmarkTests"
        ),
        .testTarget(
            name: "ProbeFilesTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProbeFilesTests",
            exclude: ["Fixtures", "make_fixtures.py", "make_gmcm_fixture.py", "make_impact_fixture.py", "make_texture_fixture.py"]
        ),
        .testTarget(
            name: "ModGridCardValuesTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModGridCardValuesTests"
        ),
        .testTarget(
            name: "CompatibilityResolutionTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/CompatibilityResolutionTests"
        ),
        .testTarget(
            name: "TextScaleTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TextScaleTests"
        ),
        .testTarget(
            name: "KeyboardShortcutCatalogTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/KeyboardShortcutCatalogTests"
        ),
        .testTarget(
            name: "ModListKeyStepTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModListKeyStepTests"
        ),
        .testTarget(
            name: "ModDetailPagerTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModDetailPagerTests"
        ),
        .testTarget(
            name: "UpdateCheckPolicyTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/UpdateCheckPolicyTests"
        ),
        .testTarget(
            name: "AppReleaseCheckTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/AppReleaseCheckTests"
        ),
        .testTarget(
            name: "InstallReportTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/InstallReportTests"
        ),
        .testTarget(
            name: "ModConflictVerdictsStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModConflictVerdictsStoreTests"
        ),
        .testTarget(
            name: "ModDependencyParserTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModDependencyParserTests"
        ),
        .testTarget(
            name: "DependencyTreeTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DependencyTreeTests"
        ),
        .testTarget(
            name: "SmapiLogDiagnosticsTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiLogDiagnosticsTests"
        ),
        .testTarget(
            name: "TranslationDiffCacheTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationDiffCacheTests"
        ),
        .testTarget(
            name: "NavigationHistoryTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NavigationHistoryTests"
        ),
        .testTarget(
            name: "DetailArrivalTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DetailArrivalTests"
        ),
        .testTarget(
            name: "TabChangePlanTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TabChangePlanTests"
        ),
        .testTarget(
            name: "NexusDownloadStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusDownloadStoreTests"
        ),
        .testTarget(
            name: "NexusAccountStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusAccountStoreTests"
        ),
        .testTarget(
            name: "ModUpdateStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModUpdateStoreTests"
        ),
        .testTarget(
            name: "ProfileTranslationStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProfileTranslationStoreTests"
        ),
        .testTarget(
            name: "TranslationHubStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationHubStoreTests"
        ),
        .testTarget(
            name: "TranslationLinkProposalTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationLinkProposalTests"
        ),
        .testTarget(
            name: "ProfileStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProfileStoreTests"
        ),
        .testTarget(
            name: "MaintenanceStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/MaintenanceStoreTests"
        ),
        .testTarget(
            name: "DiscoveryStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DiscoveryStoreTests"
        ),
        .testTarget(
            name: "ErrorHistoryStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ErrorHistoryStoreTests"
        ),
        .testTarget(
            name: "SmapiHealthStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiHealthStoreTests"
        ),
        .testTarget(
            name: "LogStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LogStoreTests"
        ),
        .testTarget(
            name: "SmapiHealthFoldTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiHealthFoldTests"
        ),
        .testTarget(
            name: "ModFolderTraversalTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModFolderTraversalTests"
        ),
        .testTarget(
            name: "ModPresenceTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModPresenceTests"
        ),
        .testTarget(
            name: "SloDiagnosticTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SloDiagnosticTests"
        ),
        .testTarget(
            name: "SloDiagnosticStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SloDiagnosticStoreTests"
        ),
        .testTarget(
            name: "MissingDependenciesTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/MissingDependenciesTests"
        ),
        .testTarget(
            name: "UpdateCountTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/UpdateCountTests"
        ),
        .testTarget(
            name: "PendingModUpdatesTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/PendingModUpdatesTests"
        ),
        .testTarget(
            name: "LogBudgetTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LogBudgetTests"
        ),
        .testTarget(
            name: "LogNoiseTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LogNoiseTests"
        ),
        .testTarget(
            name: "ModErrorHistoryTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModErrorHistoryTests"
        ),
        .testTarget(
            name: "DesignSystemTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DesignSystemTests"
        ),
        .testTarget(
            name: "BisectionEvidenceTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/BisectionEvidenceTests"
        ),
        .testTarget(
            name: "LogAttributionTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LogAttributionTests"
        ),
        .testTarget(
            name: "ManifestJSONTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ManifestJSONTests"
        ),
        .testTarget(
            name: "BisectionSessionTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/BisectionSessionTests"
        ),
        .testTarget(
            name: "ActivationHistoryTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ActivationHistoryTests"
        ),
        .testTarget(
            name: "BisectionSnapshotTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/BisectionSnapshotTests"
        ),
        .testTarget(
            name: "ModFocusResolverTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModFocusResolverTests"
        ),
        .testTarget(
            name: "SmapiLocalMetadataTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiLocalMetadataTests"
        ),
        .testTarget(
            name: "NexusModStatsTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusModStatsTests"
        ),
        .testTarget(
            name: "NexusEndorsementTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusEndorsementTests"
        ),
        .testTarget(
            name: "ModListSelectionTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModListSelectionTests"
        ),
        .testTarget(
            name: "ModListFiltersTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModListFiltersTests"
        ),
        .testTarget(
            name: "ModDependencyStatusTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModDependencyStatusTests"
        ),
        .testTarget(
            name: "ModAnomalyTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModAnomalyTests"
        ),
        .testTarget(
            name: "ModlistReportTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModlistReportTests"
        ),
        .testTarget(
            name: "PathoschildCompatibilityListTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/PathoschildCompatibilityListTests"
        ),
        .testTarget(
            name: "PathoschildNexusIndexTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/PathoschildNexusIndexTests"
        ),
        .testTarget(
            name: "ModRemovalPurgeTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModRemovalPurgeTests"
        ),
        .testTarget(
            name: "ModTrashSelectionTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModTrashSelectionTests"
        ),
        .testTarget(
            name: "ModGroupsTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModGroupsTests"
        ),
        .testTarget(
            name: "MaintenanceInventoryTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/MaintenanceInventoryTests"
        ),
        .testTarget(
            name: "ModConfigWriteGuardTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModConfigWriteGuardTests"
        ),
        .testTarget(
            name: "ModCompatibilityTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModCompatibilityTests"
        ),
        .testTarget(
            name: "FavoriteResolutionTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/FavoriteResolutionTests"
        ),
        .testTarget(
            name: "BlacklistResolutionTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/BlacklistResolutionTests"
        ),
        .testTarget(
            name: "FolderArchiveTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/FolderArchiveTests"
        ),
        .testTarget(
            name: "ModsFolderSizerTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModsFolderSizerTests"
        ),
        .testTarget(
            name: "OSJunkTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/OSJunkTests"
        ),
        .testTarget(
            name: "XMLEntitiesTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/XMLEntitiesTests"
        ),
        .testTarget(
            name: "SavesStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SavesStoreTests"
        ),
        .testTarget(
            name: "SaveTreeTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SaveTreeTests"
        ),
        .testTarget(
            name: "ModListOrderTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModListOrderTests"
        ),
        .testTarget(
            name: "ModItemFlatteningTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModItemFlatteningTests"
        ),
        .testTarget(
            name: "InstalledModRegistryTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/InstalledModRegistryTests"
        ),
        .testTarget(
            name: "NexusUpdateConsolidationTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusUpdateConsolidationTests"
        ),
        .testTarget(
            name: "NexusInstallIdRecordingTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusInstallIdRecordingTests"
        ),
        .testTarget(
            name: "NexusIdentityCandidatesTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusIdentityCandidatesTests"
        ),
        .testTarget(
            name: "NexusFallbackCheckTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusFallbackCheckTests"
        ),
        .testTarget(
            name: "SmapiVerdictsTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiVerdictsTests"
        ),
        .testTarget(
            name: "NexusIdLearningTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusIdLearningTests"
        ),
        .testTarget(
            name: "CustomAvatarStagingTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/CustomAvatarStagingTests"
        ),
        .testTarget(
            name: "NexusResumeTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusResumeTests"
        ),
        .testTarget(
            name: "NexusUpdateCheckTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusUpdateCheckTests"
        ),
        .testTarget(
            name: "NexusDownloadFlowTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusDownloadFlowTests"
        ),
        .testTarget(
            name: "NexusCategoryResolverTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusCategoryResolverTests"
        ),
        .testTarget(
            name: "ModVersionAnchorTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModVersionAnchorTests"
        ),
        .testTarget(
            name: "ModVersionAnchorRulesTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModVersionAnchorRulesTests"
        ),
        .testTarget(
            name: "ModVersionAnchorStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModVersionAnchorStoreTests"
        ),
        .testTarget(
            name: "VersionCompareTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/VersionCompareTests"
        ),
        .testTarget(
            name: "SmapiUpdateClientTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiUpdateClientTests"
        ),
        .testTarget(
            name: "SmapiUpdateRequestTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiUpdateRequestTests"
        ),
        .testTarget(
            name: "ManifestFieldsTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ManifestFieldsTests"
        ),
        .testTarget(
            name: "ManifestVersionReaderTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ManifestVersionReaderTests"
        ),
        .testTarget(
            name: "SmapiUpdateResponseTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiUpdateResponseTests"
        ),
        .testTarget(
            name: "ConfigJSONTreeTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ConfigJSONTreeTests"
        ),
        .testTarget(
            name: "ConfigJSONMergeTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ConfigJSONMergeTests"
        ),
        .testTarget(
            name: "ConfigJSONDiffTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ConfigJSONDiffTests"
        ),
        .testTarget(
            name: "ConfigEditorModelTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ConfigEditorModelTests"
        ),
        .testTarget(
            name: "DotNetMetadataTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DotNetMetadataTests"
        ),
        .testTarget(
            name: "HiddenCodeDependenciesTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/HiddenCodeDependenciesTests"
        ),
        .testTarget(
            name: "ContentPackConfigSchemaTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ContentPackConfigSchemaTests"
        ),
        .testTarget(
            name: "I18nCoverageTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/I18nCoverageTests"
        ),
        .testTarget(
            name: "SmapiLogParserTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiLogParserTests"
        ),
        .testTarget(
            name: "ContentPatcherPacksTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ContentPatcherPacksTests"
        ),
        .testTarget(
            name: "ConfigMenuCoverageTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ConfigMenuCoverageTests"
        ),
        .testTarget(
            name: "SessionEnvironmentStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SessionEnvironmentStoreTests"
        ),
        .testTarget(
            name: "BisectionCopyTests",
            path: "Tests/BisectionCopyTests"
        ),
        .testTarget(
            name: "LzxdBitstreamTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LzxdBitstreamTests"
        ),
        .testTarget(
            name: "LzxdWindowTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LzxdWindowTests"
        ),
        .testTarget(
            name: "LzxdTreeTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LzxdTreeTests"
        ),
        .testTarget(
            name: "LzxdDecoderTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LzxdDecoderTests"
        ),
        .testTarget(
            name: "XnbStringDictionaryReaderTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/XnbStringDictionaryReaderTests"
        ),
        .testTarget(
            name: "XnbOracleTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/XnbOracleTests"
        ),
        .testTarget(
            name: "GlossaryBuilderTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/GlossaryBuilderTests"
        ),
        .testTarget(
            name: "OllamaCapabilitiesTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/OllamaCapabilitiesTests"
        ),
        .testTarget(
            name: "LocalModelAdvisorTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LocalModelAdvisorTests"
        ),
        .testTarget(
            name: "GlossaryMatchingTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/GlossaryMatchingTests"
        ),
        .testTarget(
            name: "GlossaryStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/GlossaryStoreTests"
        ),
        .testTarget(
            name: "TranslationBaselineTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationBaselineTests"
        ),
        .testTarget(
            name: "TranslationBatchPlannerTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationBatchPlannerTests"
        ),
        .testTarget(
            name: "LocalLLMEndpointTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LocalLLMEndpointTests"
        ),
        .testTarget(
            name: "LocalLLMClientTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/LocalLLMClientTests"
        ),
        .testTarget(
            name: "TranslationLotTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationLotTests"
        ),
        .testTarget(
            name: "TranslationLotMergeTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationLotMergeTests"
        ),
        .testTarget(
            name: "TranslationLotArchiveTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationLotArchiveTests"
        ),
        .testTarget(
            name: "BackupBrowserTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/BackupBrowserTests"
        ),
        .testTarget(
            name: "ProfileFactoryTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProfileFactoryTests"
        ),
        .testTarget(
            name: "ArchiveListingTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ArchiveListingTests"
        ),
        .testTarget(
            name: "DownloadProgressTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DownloadProgressTests"
        ),
        .testTarget(
            name: "TranslationCoverageCacheTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationCoverageCacheTests"
        ),
        .testTarget(
            name: "ProfileTranslationCoverageTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProfileTranslationCoverageTests"
        ),
        .testTarget(
            name: "TranslationWorklistTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationWorklistTests"
        ),
        .testTarget(
            name: "ConfigBackupBrowserTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ConfigBackupBrowserTests"
        ),
        .testTarget(
            name: "ProfileDiagnosticsTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProfileDiagnosticsTests"
        ),
        .testTarget(
            name: "ProfileApplyPlanTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProfileApplyPlanTests"
        ),
        .testTarget(
            name: "SmapiVersionEvidenceTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SmapiVersionEvidenceTests"
        ),
        .testTarget(
            name: "RequestEpochTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/RequestEpochTests"
        ),
        .testTarget(
            name: "ModPlatformWarningsTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModPlatformWarningsTests"
        ),
        .testTarget(
            name: "ModFolderRenameTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModFolderRenameTests"
        ),
        .testTarget(
            name: "ModFolderBulkMoveTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModFolderBulkMoveTests"
        ),
        .testTarget(
            name: "ModTrashTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ModTrashTests"
        ),
        .testTarget(
            name: "SettingsSectionOrderTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SettingsSectionOrderTests"
        ),
        .testTarget(
            name: "NexusArchiveStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/NexusArchiveStoreTests"
        ),
        .testTarget(
            name: "ConfigLabelResolverTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ConfigLabelResolverTests"
        ),
        .testTarget(
            name: "FileRecoveryTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/FileRecoveryTests"
        ),
        .testTarget(
            name: "TranslationRecoveryTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationRecoveryTests"
        ),
        .testTarget(
            name: "FolderDigestTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/FolderDigestTests"
        ),
        .testTarget(
            name: "DeepLLiveTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DeepLLiveTests"
        ),
        .testTarget(
            name: "TranslationFragmentTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationFragmentTests"
        ),
        .testTarget(
            name: "DeepLDesktopTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DeepLDesktopTests"
        ),
        .testTarget(
            name: "KeychainSecretTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/KeychainSecretTests"
        ),
        .testTarget(
            name: "TranslationEngineTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TranslationEngineTests"
        ),
        .testTarget(
            name: "DeepLClientTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DeepLClientTests"
        ),
        .testTarget(
            name: "TokenShieldTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/TokenShieldTests"
        ),
        .testTarget(
            name: "ProfileConfigStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ProfileConfigStoreTests"
        ),
        .testTarget(
            name: "HomeAttentionTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/HomeAttentionTests"
        ),
        .testTarget(
            name: "SaveFarmerPaletteTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SaveFarmerPaletteTests"
        ),
        .testTarget(
            name: "SaveFarmNameResolverTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SaveFarmNameResolverTests"
        ),
        .testTarget(
            name: "HealthIssueTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/HealthIssueTests"
        ),
        .testTarget(
            name: "BugReportLinkTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/BugReportLinkTests"
        ),
        .testTarget(
            name: "ConfigSecretFieldTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ConfigSecretFieldTests"
        ),
        .testTarget(
            name: "ConfigRestoreWhileRunningTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ConfigRestoreWhileRunningTests"
        ),
        .testTarget(
            name: "ConfigBackupSoleCopyTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/ConfigBackupSoleCopyTests"
        ),
        .testTarget(
            name: "BackupRetentionSummaryTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/BackupRetentionSummaryTests"
        ),
        .testTarget(
            name: "SidebarOrderTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SidebarOrderTests"
        ),
        .testTarget(
            name: "CommandPaletteSearchTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/CommandPaletteSearchTests"
        ),
        .testTarget(
            name: "FolderRescanPolicyTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/FolderRescanPolicyTests"
        ),
        .testTarget(
            name: "AppSupportMigrationTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/AppSupportMigrationTests"
        ),
        .testTarget(
            name: "DefaultsMigrationTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/DefaultsMigrationTests"
        ),
        .testTarget(
            name: "SteamLoginUsersTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/SteamLoginUsersTests"
        ),
        .testTarget(
            name: "GameDirLocatorTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/GameDirLocatorTests"
        ),
        .testTarget(
            name: "GameEnvironmentStoreTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/GameEnvironmentStoreTests"
        ),
        .testTarget(
            name: "GuidedPilotTests",
            dependencies: ["StarHubTHCore"],
            path: "Tests/GuidedPilotTests"
        ),
    ],
    // ⚠️ Le bump en tools-version 6.0 bascule **toutes** les cibles en mode
    // Swift 6 par défaut : les ~30 cibles de test comprises. Ce plancher
    // explicite les garde en v5 ; seule `StarHubTHCore` monte, par son
    // `swiftSettings` (P5-L5).
    swiftLanguageModes: [.v5]
)
