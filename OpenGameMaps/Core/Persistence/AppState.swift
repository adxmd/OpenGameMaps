import Combine
import CoreLocation
import Foundation

/// Shared app state, used by both the phone scene and (later) the CarPlay scene.
/// Persists the active theme slug; the full waypoint is persisted by WaypointService.
@MainActor
final class AppState: ObservableObject {
    static let shared = AppState()

    @Published var activeTheme: ThemeModel {
        didSet { defaults.set(activeTheme.id, forKey: Keys.activeThemeID) }
    }
    @Published var waypoint: CLLocationCoordinate2D?

    private let defaults = UserDefaults.standard
    private enum Keys { static let activeThemeID = "activeThemeID" }

    private init() {
        let savedID = defaults.string(forKey: Keys.activeThemeID)
        activeTheme = savedID.flatMap(ThemeRegistry.theme(forID:)) ?? ThemeRegistry.default
    }
}
