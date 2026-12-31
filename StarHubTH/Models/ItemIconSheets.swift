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
        if let family = family(of: item) {
            let size = ItemSpriteRules.cellSize(family, furniture: entry.size)
            return familyKey(sheet: sheetName(for: entry, family: family), index: entry.spriteIndex, size: size)
        }
        let isBig = item.isBigCraftable
        let name = sheetName(for: entry, bigCraftable: isBig)
        return cacheKey(sheet: name, index: entry.spriteIndex,
                        tileHeight: isBig ? bigCraftableTileHeight : tileWidth, tint: tint(of: item))
    }

    /// La famille d'icône d'une case hors objets et hors gros objets.
    private static func family(of item: InventoryItem) -> ItemFamily? {
        item.isObject || item.isBigCraftable ? nil : item.family
    }

    /// Clé de cache d'une icône de famille : planche, index, taille de la case.
    private static func familyKey(sheet: String, index: Int, size: ItemSpriteRules.Size) -> String {
        "\(sheet)#\(index)#\(size.width)x\(size.height)"
    }

    /// L'icône d'une case de famille : la case de la planche, taille et position de la famille.
    private func familyIcon(_ family: ItemFamily, entry: GameCatalog.Entry) -> ItemIcon? {
        let name = Self.sheetName(for: entry, family: family)
        guard let sheet = lookup(name), sheet.rgba.count == sheet.width * sheet.height * 4,
              let rect = ItemSpriteRules.sourceRect(family: family, index: entry.spriteIndex, sheetWidth: sheet.width,
                                                    sheetHeight: sheet.height, size: entry.size),
              let rgba = Self.cell(of: sheet, x: rect.x, y: rect.y, width: rect.width, height: rect.height)
        else { return nil }
        return ItemIcon(width: rect.width, height: rect.height, rgba: rgba,
                        key: Self.familyKey(sheet: name, index: entry.spriteIndex,
                                            size: ItemSpriteRules.Size(width: rect.width, height: rect.height)))
    }

    /// La teinte qui compte pour l'icône : celle d'un objet simple coloré.
    private static func tint(of item: InventoryItem) -> (color: ItemTint, base: Bool)? {
        guard let color = item.color, !item.isBigCraftable else { return nil }
        return (color, item.tintsBase)
    }

    /// Format unique de la clé de cache : planche, index, hauteur de case.
    /// Deux objets de même clé partagent la même image ; la hauteur
    /// distingue un objet (16) d'un gros objet (32) qui partageraient planche
    /// et index — un objet et un gros objet d'un même mod ne se confondent
    /// pas.
    private static func cacheKey(sheet: String, index: Int, tileHeight: Int,
                                 tint: (color: ItemTint, base: Bool)? = nil) -> String {
        let plain = "\(sheet)#\(index)#\(tileHeight)"
        guard let tint else { return plain }
        return plain + "#\(tint.color.r).\(tint.color.g).\(tint.color.b).\(tint.color.a)" + (tint.base ? "b" : "")
    }

    /// L'icône d'un objet : l'entrée du catalogue donne planche et case ; la
    /// case est découpée (16×16, ou 16×32 pour un gros objet). `nil` si
    /// l'objet n'est pas dans le catalogue, si sa planche manque, si elle est
    /// incohérente (octets ≠ largeur × hauteur × 4) ou si sa case sort de la
    /// planche (objet de mod, planche plus petite) — jamais d'erreur, l'objet
    /// reste sans icône.
    func icon(for item: InventoryItem, in catalog: GameCatalog) -> ItemIcon? {
        guard let entry = catalog.entry(for: item) else { return nil }
        if let family = Self.family(of: item) { return familyIcon(family, entry: entry) }
        let isBig = item.isBigCraftable
        let name = Self.sheetName(for: entry, bigCraftable: isBig)
        guard let sheet = lookup(name) else { return nil }
        // Une planche incohérente n'est jamais découpée : la lecture de ses
        // rangées en place planterait.
        guard sheet.rgba.count == sheet.width * sheet.height * 4 else { return nil }
        let tileHeight = isBig ? Self.bigCraftableTileHeight : Self.tileWidth
        guard let rect = Self.sourceRect(index: entry.spriteIndex, sheetWidth: sheet.width,
                                         sheetHeight: sheet.height, tileHeight: tileHeight) else { return nil }
        guard var rgba = Self.cell(of: sheet, x: rect.x, y: rect.y, width: Self.tileWidth, height: tileHeight) else { return nil }
        let tint = Self.tint(of: item)
        if let tint {
            if tint.base {
                Self.multiply(&rgba, by: tint.color)
            } else if let layerRect = Self.sourceRect(index: entry.spriteIndex + 1, sheetWidth: sheet.width,
                                                      sheetHeight: sheet.height, tileHeight: tileHeight),
                      var layer = Self.cell(of: sheet, x: layerRect.x, y: layerRect.y, width: Self.tileWidth, height: tileHeight) {
                // Case suivante teintée, posée sur la base ; hors planche : la base seule.
                Self.multiply(&layer, by: tint.color)
                Self.composite(layer, over: &rgba)
            }
        }
        return ItemIcon(width: Self.tileWidth, height: tileHeight, rgba: rgba,
                        key: Self.cacheKey(sheet: name, index: entry.spriteIndex, tileHeight: tileHeight, tint: tint))
    }

    /// Les pixels d'une case : un rang est une tranche contiguë de la planche.
    private static func cell(of sheet: XnbTexture, x: Int, y: Int, width: Int, height: Int) -> [UInt8]? {
        let stride = sheet.width * 4
        let sliceLength = width * 4
        // Boucle explicite : le flatMap en ligne dépassait le temps de
        // vérification de type du compilateur Swift 6.0 de la CI.
        var rgba = [UInt8]()
        rgba.reserveCapacity(height * sliceLength)
        for row in 0..<height {
            let start: Int = (y + row) * stride + x * 4
            rgba += sheet.rgba[start ..< start + sliceLength]
        }
        return rgba
    }

    /// Teinte des pixels prémultipliés : chaque canal × la couleur / 255, et
    /// l'alpha de la couleur réduit aussi les canaux (ils restent prémultipliés).
    private static func multiply(_ rgba: inout [UInt8], by tint: ItemTint) {
        let factors = [Int(tint.r), Int(tint.g), Int(tint.b)]
        let alpha = Int(tint.a)
        var offset = 0
        while offset + 3 < rgba.count {
            for channel in 0..<3 {
                rgba[offset + channel] = UInt8(Int(rgba[offset + channel]) * factors[channel] / 255 * alpha / 255)
            }
            rgba[offset + 3] = UInt8(Int(rgba[offset + 3]) * alpha / 255)
            offset += 4
        }
    }

    /// `layer` posé sur `base`, tous deux prémultipliés : `layer + base × (1 − alpha du calque)`.
    private static func composite(_ layer: [UInt8], over base: inout [UInt8]) {
        var offset = 0
        while offset + 3 < base.count && offset + 3 < layer.count {
            let inverse = 255 - Int(layer[offset + 3])
            for channel in 0..<4 {
                base[offset + channel] = UInt8(min(255, Int(layer[offset + channel]) + Int(base[offset + channel]) * inverse / 255))
            }
            offset += 4
        }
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

    /// La planche d'une entrée de famille : `Texture` (séparateur du jeu `\`, converti en `/`),
    /// sinon la planche par défaut de la famille.
    static func sheetName(for entry: GameCatalog.Entry, family: ItemFamily) -> String {
        if let texture = entry.texture, !texture.isEmpty {
            return texture.replacingOccurrences(of: "\\", with: "/")
        }
        return ItemSpriteRules.defaultSheet(family)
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
