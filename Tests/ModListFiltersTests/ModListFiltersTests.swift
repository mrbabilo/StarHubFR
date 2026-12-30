import Testing
@testable import StarHubTHCore

/// `focus(on:)` ramène la liste à un état où le mod visé est forcément visible.
/// (Les tests de pagination sont partis avec le champ `page`, le 2026-12-30 :
/// la liste est continue.)
struct ModListFiltersTests {

    @Test func focusLiftsEveryFilter() {
        var filters = ModListFilters()
        filters.scope = .disabled
        filters.category = .uncategorized
        filters.configOnly = true
        filters.favoritesOnly = true
        filters.blacklistedOnly = true
        filters.frenchTranslation = .stale
        filters.search = "ancienne"

        filters.focus(on: "Ridgeside")

        #expect(filters.scope == .all)
        #expect(filters.category == .all)
        #expect(!filters.configOnly)
        #expect(!filters.favoritesOnly)
        #expect(!filters.blacklistedOnly)
        #expect(filters.frenchTranslation == .off)
        #expect(filters.search == "Ridgeside")
    }
}
