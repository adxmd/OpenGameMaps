import Foundation

/// A game-aesthetic map theme. `styleURL` points at the bundled base style.json
/// (authored against the standard OpenMapTiles schema); the active `TileProvider`
/// supplies the data endpoints at load time via `StyleComposer`.
struct ThemeModel: Identifiable, Codable, Hashable {
    let id: String
    let displayName: String
    let styleURL: URL
    let palette: ThemePalette
    let waypointIconName: String
    let userLocationIconName: String
}

/// UI-chrome color tokens (hex strings) so SwiftUI surfaces match the map theme.
struct ThemePalette: Codable, Hashable {
    let accent: String
    let background: String
    let surface: String
    let onSurface: String
}
