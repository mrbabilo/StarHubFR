import Foundation

/// Un JSON du disque d'un pack ou d'un mod par la porte commune :
/// `ManifestJSON.decode`, conscient des chaînes — jamais la regex de §4.2,
/// que la bannière `//****` de SVE piégerait (mesure D0). Un BOM UTF-8 en
/// tête (revue B6-D — certains éditeurs Windows en posent) se retire ici,
/// avant `ManifestJSON.decode` : la consommation de la marque par
/// `String(data:encoding:)` n'est garantie sur aucune plateforme, et le
/// contrat ne doit pas reposer sur `ManifestJSON`, qui juge des manifestes.
enum PackFile {
    static func json(_ url: URL) -> [String: Any]? {
        guard let data = FileManager.default.contents(atPath: url.path),
              let raw = String(data: data, encoding: .utf8) else { return nil }
        let text = raw.hasPrefix("\u{FEFF}") ? String(raw.dropFirst()) : raw
        return ManifestJSON.decode(text)
    }
}
