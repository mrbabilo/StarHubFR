import CoreGraphics
import Foundation

/// L'icône découpée d'un objet (B6-C2) : les pixels RGBA prémultipliés de sa
/// case dans la planche, plus une clé de cache des vues.
struct ItemIcon: Sendable, Equatable {
    let width: Int
    let height: Int
    let rgba: [UInt8]
    /// Clé de cache des vues : `"<planche>#<index>#<hauteur de case>"`.
    let key: String

    /// L'image prête à dessiner : RGBA 8 bits par canal, alpha
    /// prémultiplié (`premultipliedLast`), espace `deviceRGB` — le seul
    /// format que le lecteur `XnbTexture` livre. `nil` si CoreGraphics
    /// refuse (dimensions ou taille des données incohérentes).
    func cgImage() -> CGImage? {
        guard width > 0, height > 0, rgba.count == width * height * 4 else { return nil }
        guard let provider = CGDataProvider(data: Data(rgba) as CFData) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                       bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }
}

/// Les planches d'icônes du jeu, lues à la demande (`ItemIconMemory`, partagée
/// par toutes les parties du processus) puis découpées. Aucune donnée du jeu
/// écrite ni dans une partie ni sur disque.
struct ItemIconSheets: Sendable {
    private let lookup: @Sendable (String) -> XnbTexture?

    /// Des planches données d'avance (tests).
    init(sheets: [String: XnbTexture]) {
        lookup = { sheets[$0] }
    }

    /// Les planches du dossier `Content`, lues à la première demande.
    /// `catalog.modTextures` : les PNG des packs pour les planches que le jeu n'a pas.
    init(gameContent: URL, catalog: GameCatalog, memory: ItemIconMemory = .forApp) {
        let modTextures = catalog.modTextures
        lookup = { memory.sheet(named: $0, gameContent: gameContent, modTextures: modTextures) }
    }

    func sheet(named name: String) -> XnbTexture? { lookup(name) }

    /// Planches par défaut du jeu (mesure C0) : objets et gros objets.
    private static let defaultObjectName = "Maps/springobjects"
    private static let defaultBigCraftableName = "TileSheets/Craftables"

    /// Une case fait 16 de large ; 16 de haut pour un objet, 32 pour un gros
    /// objet (grille de `SpriteIndex` du jeu).
    private static let tileWidth = 16
    private static let bigCraftableTileHeight = 32

    /// La clé de cache de l'icône d'un objet (B6-C revue finale), calculée
    /// **sans découper** : la session la consulte avant `icon(for:in:)`,
    /// pour que la découpe n'ait lieu qu'en cas d'absence du cache. Égale au
    /// `key` de l'icône correspondante (même formatage, via `cacheKey`).
    /// `nil` si l'objet n'a pas d'entrée dans le catalogue.
    static func iconKey(for item: InventoryItem, in catalog: GameCatalog) -> String? {
        guard let entry = catalog.entry(for: item) else { return nil }
        let isBig = item.isBigCraftable
        let name = sheetName(for: entry, bigCraftable: isBig)
        return cacheKey(sheet: name, index: entry.spriteIndex,
                        tileHeight: isBig ? bigCraftableTileHeight : tileWidth)
    }

    /// Format unique de la clé de cache : planche, index, hauteur de case.
    /// Deux objets de même clé partagent la même image ; la hauteur
    /// distingue un objet (16) d'un gros objet (32) qui partageraient planche
    /// et index — un objet et un gros objet d'un même mod ne se confondent
    /// pas.
    private static func cacheKey(sheet: String, index: Int, tileHeight: Int) -> String {
        "\(sheet)#\(index)#\(tileHeight)"
    }

    /// L'icône d'un objet : l'entrée du catalogue donne planche et case ; la
    /// case est découpée (16×16, ou 16×32 pour un gros objet). `nil` si
    /// l'objet n'est pas dans le catalogue, si sa planche manque, si elle est
    /// incohérente (octets ≠ largeur × hauteur × 4) ou si sa case sort de la
    /// planche (objet de mod, planche plus petite) — jamais d'erreur, l'objet
    /// reste sans icône.
    func icon(for item: InventoryItem, in catalog: GameCatalog) -> ItemIcon? {
        guard let entry = catalog.entry(for: item) else { return nil }
        let isBig = item.isBigCraftable
        let name = Self.sheetName(for: entry, bigCraftable: isBig)
        guard let sheet = lookup(name) else { return nil }
        // Une planche incohérente n'est jamais découpée : la lecture de ses
        // rangées en place planterait.
        guard sheet.rgba.count == sheet.width * sheet.height * 4 else { return nil }
        let tileHeight = isBig ? Self.bigCraftableTileHeight : Self.tileWidth
        guard let rect = Self.sourceRect(index: entry.spriteIndex, sheetWidth: sheet.width,
                                         sheetHeight: sheet.height, tileHeight: tileHeight) else { return nil }
        // Un rang de la case : une tranche contiguë de la planche.
        let stride = sheet.width * 4
        let sliceLength = Self.tileWidth * 4
        // Boucle explicite : le flatMap en ligne dépassait le temps de
        // vérification de type du compilateur Swift 6.0 de la CI.
        var rgba = [UInt8]()
        rgba.reserveCapacity(tileHeight * sliceLength)
        for row in 0..<tileHeight {
            let start: Int = (rect.y + row) * stride + rect.x * 4
            rgba += sheet.rgba[start ..< start + sliceLength]
        }
        return ItemIcon(width: Self.tileWidth, height: tileHeight, rgba: rgba,
                        key: Self.cacheKey(sheet: name, index: entry.spriteIndex, tileHeight: tileHeight))
    }

    /// La planche d'une entrée : `Texture` quand elle est remplie (le
    /// séparateur du jeu est `\`, converti en `/`), sinon la planche par
    /// défaut de sa table.
    static func sheetName(for entry: GameCatalog.Entry, bigCraftable: Bool) -> String {
        if let texture = entry.texture, !texture.isEmpty {
            return texture.replacingOccurrences(of: "\\", with: "/")
        }
        return bigCraftable ? defaultBigCraftableName : defaultObjectName
    }

    /// L'origine de la case `index` dans la planche : colonnes = largeur / 16,
    /// `x = index % colonnes * 16`, `y = index / colonnes * tileHeight`.
    /// `nil` si l'index est négatif, la planche trop étroite, ou si la case
    /// dépasse le bas de la planche.
    static func sourceRect(index: Int, sheetWidth: Int, sheetHeight: Int, tileHeight: Int) -> (x: Int, y: Int)? {
        let columns = sheetWidth / tileWidth
        guard index >= 0, columns > 0 else { return nil }
        let x = index % columns * tileWidth
        let y = index / columns * tileHeight
        guard y + tileHeight <= sheetHeight else { return nil }
        return (x, y)
    }
}
