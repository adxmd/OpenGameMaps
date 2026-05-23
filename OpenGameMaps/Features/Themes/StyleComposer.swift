import Foundation

/// Merges a theme's bundled "look" (layers/paint) with the active provider's data
/// endpoints, writing a ready-to-load MapLibre style into the caches directory.
enum StyleComposer {
    enum ComposerError: Error { case invalidStyleJSON }

    static func composedStyleURL(theme: ThemeModel, provider: TileProvider) throws -> URL {
        // A remote fallback style (no bundled file) is already complete; load as-is.
        guard theme.styleURL.isFileURL else { return theme.styleURL }

        let data = try Data(contentsOf: theme.styleURL)
        guard var style = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ComposerError.invalidStyleJSON
        }

        var sources = (style["sources"] as? [String: Any]) ?? [:]
        var vectorSource: [String: Any] = ["type": "vector", "attribution": provider.attribution]
        if let template = provider.tileURLTemplate {
            vectorSource["tiles"] = [template]
            vectorSource["minzoom"] = 0
            vectorSource["maxzoom"] = provider.tileMaxZoom
        } else if let tileJSON = provider.tileJSONURL {
            vectorSource["url"] = tileJSON.absoluteString
        }
        sources[provider.vectorSourceName] = vectorSource
        style["sources"] = sources

        style["glyphs"] = provider.glyphsURLTemplate
        if let sprite = provider.spriteURL, !sprite.isEmpty {
            style["sprite"] = sprite
        } else {
            style.removeValue(forKey: "sprite")
        }

        let outData = try JSONSerialization.data(withJSONObject: style)
        let outURL = FileManager.default
            .urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("\(theme.id).composed.json")
        try outData.write(to: outURL, options: .atomic)
        return outURL
    }
}
