/// R6 (audit UX 2026-10-16) — la page d'une partie à trois segments.
/// Fichier à part : `L10n.swift` est verrouillé par le cliquet de taille.
extension L10n.Saves {
    static let segmentDetails = "save_segment_details"
    static let segmentMods = "save_segment_mods"
    static let segmentModsAction = "save_action_mods"
    /// A2 — le segment « Coffres ».
    static let segmentChests = "saves_segment_chests"
    static let chestsEmpty = "saves_chests_empty"
    static let chestsNoMatch = "saves_chests_no_match"
    static let chestsSearch = "saves_chests_search"
    static let chestsShared = "saves_chests_shared"
    static let chestReadOnly = "saves_chest_read_only"
    static let chestNotEditable = "saves_chest_not_editable"
    /// Cases et cases occupées d'un coffre, chacune au pluriel juste (`plural`).
    static let chestSlotCount = "saves_chest_slot_count"
    static let chestUsedCount = "saves_chest_used_count"
    static let chestFridge = "saves_chest_fridge"
    static let chestJunimo = "saves_chest_junimo"
    static let chestDefault = "saves_chest_default"
    static let chestPick = "saves_chest_pick"
    static let chestAllEmpty = "saves_chest_all_empty"
    /// B4 — les noms du jeu indisponibles, ligne au-dessus du sac.
    static let catalogGameNotFound = "saves_catalog_game_not_found"
    static let catalogUnreadable = "saves_catalog_unreadable"
    static let modItemsLoading = "saves_mod_items_loading"
    /// Le nombre de sauvegardes de l'historique, au pluriel juste (`plural`).
    static let timelineBackupCount = "saves_timeline_backup_count"
}

/// N-08 — la section des gestes dans la palette.
extension L10n.Palette {
    static let sectionActions = "palette_section_actions"
}

/// N-04 — rescanner le parc à la demande (menu Fichier, ⇧⌘R).
extension L10n.Main {
    static let rescanMods = "main_rescan_mods"
}
