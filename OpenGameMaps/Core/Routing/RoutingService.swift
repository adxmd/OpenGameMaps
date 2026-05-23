import Combine
import CoreLocation
import Foundation

@MainActor
final class RoutingService: ObservableObject {
    @Published private(set) var route: [CLLocationCoordinate2D] = []

    private let backend: RoutingBackend
    private var task: Task<Void, Never>?

    init(backend: RoutingBackend = .active) {
        self.backend = backend
    }

    func updateRoute(from origin: CLLocationCoordinate2D?, to destination: CLLocationCoordinate2D?) {
        task?.cancel()
        guard let origin, let destination else {
            route = []
            return
        }
        task = Task {
            let result = await backend.route(from: origin, to: destination)
            guard !Task.isCancelled else { return }
            route = result
        }
    }

    func clear() {
        task?.cancel()
        route = []
    }
}
