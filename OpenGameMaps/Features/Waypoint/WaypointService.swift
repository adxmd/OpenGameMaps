import Combine
import CoreLocation
import Foundation

@MainActor
final class WaypointService: ObservableObject {
    @Published var waypoint: CLLocationCoordinate2D?

    private let defaults = UserDefaults.standard
    private enum Keys {
        static let hasWaypoint = "waypoint.set"
        static let lat = "waypoint.lat"
        static let lon = "waypoint.lon"
    }

    init() {
        if defaults.bool(forKey: Keys.hasWaypoint) {
            let coord = CLLocationCoordinate2D(
                latitude: defaults.double(forKey: Keys.lat),
                longitude: defaults.double(forKey: Keys.lon)
            )
            waypoint = coord
            AppState.shared.waypoint = coord
        }
    }

    func set(_ coordinate: CLLocationCoordinate2D) {
        waypoint = coordinate
        defaults.set(true, forKey: Keys.hasWaypoint)
        defaults.set(coordinate.latitude, forKey: Keys.lat)
        defaults.set(coordinate.longitude, forKey: Keys.lon)
        AppState.shared.waypoint = coordinate
    }

    func clear() {
        waypoint = nil
        defaults.set(false, forKey: Keys.hasWaypoint)
        AppState.shared.waypoint = nil
    }
}
