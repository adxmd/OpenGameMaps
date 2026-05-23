import Foundation

/// The shipped themes. Each maps to a bundled `<slug>.style.json` resource.
enum ThemeRegistry {
    static let crimeCityRadar = ThemeModel(
        id: "crime-city-radar",
        displayName: "Crime City Radar",
        styleURL: styleURL(forSlug: "crime-city-radar"),
        palette: ThemePalette(accent: "#FFD400", background: "#1A1F22", surface: "#232A2E", onSurface: "#FFFFFF"),
        waypointIconName: "waypoint",
        userLocationIconName: "user-chevron"
    )

    static let all: [ThemeModel] = [crimeCityRadar]
    static let `default` = crimeCityRadar

    static func theme(forID id: String) -> ThemeModel? {
        all.first { $0.id == id }
    }

    private static func styleURL(forSlug slug: String) -> URL {
        let name = "\(slug).style"
        let candidates = [
            Bundle.main.url(forResource: name, withExtension: "json"),
            Bundle.main.url(forResource: name, withExtension: "json", subdirectory: "Resources/Themes/\(slug)"),
            Bundle.main.url(forResource: name, withExtension: "json", subdirectory: slug),
        ].compactMap { $0 }
        if let url = candidates.first { return url }
        // Bundled style missing — fall back to a complete remote style so the map still renders.
        return URL(string: "https://tiles.openfreemap.org/styles/liberty")!
    }
}
