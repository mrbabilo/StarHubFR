import Foundation

/// B6 inventaire illustré — la mémoire du processus des planches d'icônes et du
/// catalogue du jeu. Mesure (`Zofia`) : lire les 1 053 planches d'un coup coûtait
/// 6,1 s **à chaque partie ouverte** ; une planche se lit maintenant à la première
/// demande, puis sert toutes les parties suivantes. Sûr depuis n'importe quel
/// fil (il court dans des tâches détachées) : tout l'état vit sous `lock`, et
/// une planche demandée en parallèle n'est lue qu'une fois. `@unchecked
/// Sendable` : l'état vivant ne sort jamais du verrou (AGENTS.md §4.6).
final class ItemIconMemory: @unchecked Sendable {
    /// Lit une planche : le `.xnb` du jeu, sinon le PNG du pack qui l'a `Load`.
    typealias SheetReader = @Sendable (_ name: String, _ gameContent: URL, _ modTextures: [String: URL]) -> XnbTexture?

    /// La mémoire de l'app, posée une fois (`let` immuable, état sous verrou).
    static var forApp: ItemIconMemory { appMemory }

    private let reader: SheetReader
    private let lock = NSLock()
    /// Le catalogue du jeu seul (sans mods), par dossier et langue : la dernière
    /// lecture réussie, la mémoire reste bornée.
    private var keptCatalog: (key: String, value: GameCatalog)?
    /// Les planches lues, par dossier `Content`, nom et PNG de mod éventuel ;
    /// `nil` = absence mémorisée.
    private var keptContent: String?
    private var sheets: [String: XnbTexture?] = [:]

    init(reader: @escaping SheetReader = ItemIconMemory.readFromDisk) {
        self.reader = reader
    }

    /// Le catalogue du jeu : `load` ne court que si le dossier ou la langue ont
    /// changé. Un échec n'est pas gardé (le jeu peut apparaître entre-temps).
    func catalog(gameDir: String, language: String,
                 load: @Sendable () -> Result<GameCatalog, CatalogProblem>) -> Result<GameCatalog, CatalogProblem> {
        lock.lock()
        defer { lock.unlock() }
        let key = "\(gameDir)\u{0}\(language)"
        if let keptCatalog, keptCatalog.key == key { return .success(keptCatalog.value) }
        let result = load()
        if case .success(let value) = result { keptCatalog = (key, value) }
        return result
    }

    /// La planche `name`, lue une seule fois. Une autre racine `Content` repart
    /// d'une mémoire vide ; un autre PNG de mod pour la même planche se relit.
    func sheet(named name: String, gameContent: URL, modTextures: [String: URL]) -> XnbTexture? {
        lock.lock()
        defer { lock.unlock() }
        if keptContent != gameContent.path {
            keptContent = gameContent.path
            sheets = [:]
        }
        let key = name + "\u{0}" + (modTextures[ContentPatcherObjects.assetKey(name)]?.path ?? "")
        if let known = sheets[key] { return known }
        let read = reader(name, gameContent, modTextures)
        sheets[key] = .some(read)
        return read
    }

    /// Le lecteur réel. Le jeu l'emporte : un mod qui retexture
    /// `Maps/springobjects` ne remplace pas la planche du jeu (B6-D3). Une
    /// planche illisible (format refusé, PNG corrompu ou démesuré) vaut absente.
    static func readFromDisk(name: String, gameContent: URL, modTextures: [String: URL]) -> XnbTexture? {
        let url = gameContent.appendingPathComponent(name + ".xnb")
        guard let data = FileManager.default.contents(atPath: url.path) else {
            guard let png = modTextures[ContentPatcherObjects.assetKey(name)] else { return nil }
            return PngTexture.read(png)
        }
        do { return try XnbTexture.read(data) } catch { return nil }
    }
}

private let appMemory = ItemIconMemory()
