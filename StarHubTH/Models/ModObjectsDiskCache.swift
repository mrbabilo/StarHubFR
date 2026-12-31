import Foundation

/// Le cache des packs Content Patcher (`cachedRead`) gardé sur disque d'un lancement à
/// l'autre : une app relancée sur les mêmes mods ne relit que les packs qui ont bougé.
/// Un seul fichier (plist binaire : dates exactes), un pack par dossier avec son état
/// (`ModPackEntry`). Fichier absent, illisible ou d'un autre format : vide, on relit.
/// Écrire échoue : rien, le cache n'est qu'un raccourci. Jamais écrit dans un mod ni dans
/// une partie. Sans fil imposé ; appelé sous le verrou de `cachedRead`.
struct ModObjectsDiskCache: Sendable {
    let file: URL

    /// Le fichier de l'app (Application Support) ; `nil` sans dossier de support.
    static var forApp: ModObjectsDiskCache? {
        AppSupport.directory.map { ModObjectsDiskCache(file: $0.appendingPathComponent("mod_items_cache.plist")) }
    }

    func load() -> [String: ModPackEntry] {
        guard let data = FileManager.default.contents(atPath: file.path) else { return [:] }
        do {
            return try PropertyListDecoder().decode([String: ModPackEntry].self, from: data)
        } catch {
            return [:] // ancien format ou fichier abîmé : on relit
        }
    }

    func store(_ packs: [String: ModPackEntry]) {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        do {
            try encoder.encode(packs).write(to: file, options: .atomic)
        } catch {
            return // cache seulement : la prochaine ouverture relira
        }
    }
}
