import Combine
import CoreLocation
import Foundation
import MapLibreSwiftUI

@MainActor
final class MapViewModel: ObservableObject {
    @Published var styleURL: URL
    @Published var camera: MapViewCamera

    private let provider: TileProvider

    init(provider: TileProvider = .default, theme: ThemeModel = ThemeRegistry.default) {
        self.provider = provider
        styleURL = (try? StyleComposer.composedStyleURL(theme: theme, provider: provider)) ?? theme.styleURL
        // Default to a city view so the first frame shows streets, not open ocean.
        // Replaced by user-location tracking once LocationService lands.
        camera = .center(CLLocationCoordinate2D(latitude: 40.7484, longitude: -73.9857), zoom: 13)
    }

    func apply(theme: ThemeModel) {
        guard let url = try? StyleComposer.composedStyleURL(theme: theme, provider: provider) else { return }
        styleURL = url
    }

    func recenterOnUser() {
        camera = .trackUserLocation(zoom: 15)
    }

    func focus(on coordinate: CLLocationCoordinate2D) {
        camera = .center(coordinate, zoom: 15)
    }
}
