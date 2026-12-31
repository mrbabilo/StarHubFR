import Foundation

/// Les icônes d'objets découpées, gardées sur disque d'un lancement à l'autre
/// (`ItemIconMemory.icon`) : une partie rouverte n'a plus à relire ni décoder les planches
/// du jeu et des mods. Un seul fichier (plist binaire), une icône par clé avec le chemin et
/// la date de sa planche source — une planche changée (mise à jour du jeu ou du mod) la
/// fait redécouper. Fichier absent ou abîmé : vide ; écriture ratée : rien, ce n'est qu'un
/// raccourci. Jamais écrit dans le jeu, un mod ou une partie.
struct ItemIconDiskCache: Sendable {
    struct Stored: Codable, Equatable, Sendable {
        let source: String
        let modified: Date
        let width: Int
        let height: Int
        /// RGBA prémultiplié, comme `ItemIcon.rgba`.
        let rgba: Data
    }

    let file: URL

    /// Le fichier de l'app (Application Support) ; `nil` sans dossier de support.
    static var forApp: ItemIconDiskCache? {
        AppSupport.directory.map { ItemIconDiskCache(file: $0.appendingPathComponent("item_icons_cache.plist")) }
    }

    func load() -> [String: Stored] {
        guard let data = FileManager.default.contents(atPath: file.path) else { return [:] }
        do {
            return try PropertyListDecoder().decode([String: Stored].self, from: data)
        } catch {
            return [:] // ancien format ou fichier abîmé : on redécoupe
        }
    }

    func store(_ icons: [String: Stored]) {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        do {
            try encoder.encode(icons).write(to: file, options: .atomic)
        } catch {
            return // cache seulement
        }
    }
}
