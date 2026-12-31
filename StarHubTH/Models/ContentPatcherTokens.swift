import Foundation

/// Jetons `{{ Nom }}` : sans casse, espaces tolérés ; à argument (`:`, `|`)
/// — sauf le `{{i18n:…}}` du `DisplayName` — ils restent tel quels et la
/// chaîne compte comme non résolue.
enum ContentPatcherTokens {
    /// Les jetons connus remplacés, les autres gardés ; `resolved` faux
    /// s'il en reste un.
    static func substitute(_ s: String, _ values: [String: String]) -> (text: String, resolved: Bool) {
        var out = ""
        out.reserveCapacity(s.count)
        var resolved = true
        var rest = Substring(s)
        while let open = rest.range(of: "{{") {
            out.append(contentsOf: rest[..<open.lowerBound])
            let body = rest[open.upperBound...]
            // `{{` sans fermeture : du texte, pas un jeton.
            guard let close = body.range(of: "}}") else {
                out.append(contentsOf: body)
                return (out, resolved)
            }
            let name = body[..<close.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
            if let value = value(of: name, in: values) {
                out += value
            } else {
                out.append(contentsOf: rest[..<close.upperBound])
                if !name.isEmpty { resolved = false }
            }
            rest = rest[close.upperBound...]
        }
        out.append(contentsOf: rest)
        return (out, resolved)
    }

    /// Les trois formes d'une cible de `Load` (seul endroit où elles existent).
    static func targetTokens(_ target: String) -> [String: String] {
        let path = target.replacingOccurrences(of: "\\", with: "/")
        let parts = path.split(separator: "/")
        return ["target": path,
                "targetwithoutpath": parts.last.map(String.init) ?? "",
                "targetpathonly": parts.dropLast().joined(separator: "/")]
    }

    /// `{{ i18n:clé }}` occupant toute la chaîne → la clé.
    static func i18nKey(_ s: String) -> String? {
        guard let open = s.range(of: "{{"),
              let close = s.range(of: "}}", range: open.upperBound..<s.endIndex),
              s[..<open.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              s[close.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let inner = s[open.upperBound..<close.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
        guard let colon = inner.firstIndex(of: ":"),
              inner[..<colon].trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "i18n" else { return nil }
        let key = inner[inner.index(after: colon)...].trimmingCharacters(in: .whitespacesAndNewlines)
        return key.isEmpty || key.contains("|") ? nil : key
    }

    /// Nom de jeton utilisable : non vide, sans argument.
    private static func value(of name: String, in values: [String: String]) -> String? {
        guard !name.isEmpty, !name.contains(":"), !name.contains("|") else { return nil }
        return values[name.lowercased()]
    }
}
