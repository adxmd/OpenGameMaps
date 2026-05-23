import Foundation

/// A swappable source of vector tiles + glyphs + sprites. Themes describe only the
/// *look*; the provider supplies the *data*. Every provider here serves the
/// OpenMapTiles schema, so themes are portable across them by swapping the provider.
///
/// Some providers (Stadia, MapTiler) don't propagate the API key from their TileJSON
/// into the tile URLs, so we use an explicit `tileURLTemplate` (key embedded) instead
/// of a TileJSON `url`. Keyless providers can use `tileJSONURL`.
struct TileProvider: Identifiable, Hashable {
    let id: String
    let displayName: String
    /// The `sources` key that theme layers reference (kept identical across providers).
    let vectorSourceName: String
    /// Explicit `{z}/{x}/{y}` tile template, with any key embedded. Preferred for keyed providers.
    let tileURLTemplate: String?
    /// TileJSON URL, used only when `tileURLTemplate` is nil.
    let tileJSONURL: URL?
    let tileMaxZoom: Int
    let glyphsURLTemplate: String
    /// Sprite base URL, or nil to omit (the themes use no `icon-image` yet).
    let spriteURL: String?
    let attribution: String
}

extension TileProvider {
    /// Backend selector — flip this one value to switch tile providers app-wide.
    enum Backend {
        /// Keyless, free, no signup. No SLA: can rate-limit under heavy/abusive load.
        case openFreeMap
        /// Reliable CDN. Needs a free API key in `Secrets.swift`. Free tier is non-commercial.
        case stadia
    }

    static let activeBackend: Backend = .openFreeMap

    static var `default`: TileProvider {
        switch activeBackend {
        case .openFreeMap: openFreeMap
        case .stadia: stadia(apiKey: Secrets.stadiaAPIKey)
        }
    }

    static func stadia(apiKey: String) -> TileProvider {
        TileProvider(
            id: "stadia",
            displayName: "Stadia Maps",
            vectorSourceName: "openmaptiles",
            tileURLTemplate: "https://tiles.stadiamaps.com/data/openmaptiles/{z}/{x}/{y}.pbf?api_key=\(apiKey)",
            tileJSONURL: nil,
            tileMaxZoom: 14,
            glyphsURLTemplate: "https://tiles.stadiamaps.com/fonts/{fontstack}/{range}.pbf?api_key=\(apiKey)",
            spriteURL: nil,
            attribution: "© Stadia Maps © OpenMapTiles © OpenStreetMap contributors"
        )
    }

    static func mapTiler(apiKey: String) -> TileProvider {
        TileProvider(
            id: "maptiler",
            displayName: "MapTiler",
            vectorSourceName: "openmaptiles",
            tileURLTemplate: "https://api.maptiler.com/tiles/v3/{z}/{x}/{y}.pbf?key=\(apiKey)",
            tileJSONURL: nil,
            tileMaxZoom: 14,
            glyphsURLTemplate: "https://api.maptiler.com/fonts/{fontstack}/{range}.pbf?key=\(apiKey)",
            spriteURL: nil,
            attribution: "© MapTiler © OpenStreetMap contributors"
        )
    }

    /// Keyless, but its tile delivery has proven unreliable (HTTP 403). Kept for reference.
    static let openFreeMap = TileProvider(
        id: "openfreemap",
        displayName: "OpenFreeMap",
        vectorSourceName: "openmaptiles",
        tileURLTemplate: nil,
        tileJSONURL: URL(string: "https://tiles.openfreemap.org/planet")!,
        tileMaxZoom: 14,
        glyphsURLTemplate: "https://tiles.openfreemap.org/fonts/{fontstack}/{range}.pbf",
        spriteURL: "https://tiles.openfreemap.org/sprites/ofm_f384/ofm",
        attribution: "© OpenStreetMap contributors"
    )
}
