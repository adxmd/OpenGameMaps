import CoreLocation
import Foundation

/// Swappable routing backend — flip `active` to change providers app-wide (mirrors
/// the tile-provider pattern). Returns a road-following polyline from origin to
/// destination. The shortest/fastest-path math is done by the routing engine
/// (Valhalla/OSRM); we just request and draw the result.
enum RoutingBackend {
    case stadiaValhalla(apiKey: String)
    case osrmDemo

    static let active: RoutingBackend = .stadiaValhalla(apiKey: Secrets.stadiaAPIKey)

    nonisolated func route(
        from origin: CLLocationCoordinate2D,
        to destination: CLLocationCoordinate2D
    ) async -> [CLLocationCoordinate2D] {
        switch self {
        case let .stadiaValhalla(apiKey):
            return await Self.stadiaValhallaRoute(apiKey: apiKey, origin: origin, destination: destination)
        case .osrmDemo:
            return await Self.osrmRoute(origin: origin, destination: destination)
        }
    }

    // MARK: Stadia Maps (Valhalla)

    private nonisolated static func stadiaValhallaRoute(
        apiKey: String,
        origin: CLLocationCoordinate2D,
        destination: CLLocationCoordinate2D
    ) async -> [CLLocationCoordinate2D] {
        guard var components = URLComponents(string: "https://api.stadiamaps.com/route/v1") else { return [] }
        components.queryItems = [URLQueryItem(name: "api_key", value: apiKey)]
        guard let url = components.url else { return [] }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = [
            "locations": [
                ["lat": origin.latitude, "lon": origin.longitude],
                ["lat": destination.latitude, "lon": destination.longitude],
            ],
            "costing": "auto",
            "directions_options": ["units": "kilometers"],
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let trip = json["trip"] as? [String: Any],
              let legs = trip["legs"] as? [[String: Any]] else { return [] }

        // Valhalla encodes route shapes with 6-digit precision.
        return legs.compactMap { $0["shape"] as? String }
            .flatMap { Polyline.decode($0, precision: 1e6) }
    }

    // MARK: OSRM (keyless demo server)

    private nonisolated static func osrmRoute(
        origin: CLLocationCoordinate2D,
        destination: CLLocationCoordinate2D
    ) async -> [CLLocationCoordinate2D] {
        let coords = "\(origin.longitude),\(origin.latitude);\(destination.longitude),\(destination.latitude)"
        guard let url = URL(string: "https://router.project-osrm.org/route/v1/driving/\(coords)?overview=full&geometries=geojson") else { return [] }

        guard let (data, response) = try? await URLSession.shared.data(from: url),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let routes = json["routes"] as? [[String: Any]],
              let geometry = routes.first?["geometry"] as? [String: Any],
              let coordinates = geometry["coordinates"] as? [[Double]] else { return [] }

        return coordinates.compactMap { pair in
            pair.count == 2 ? CLLocationCoordinate2D(latitude: pair[1], longitude: pair[0]) : nil
        }
    }
}

/// Google/Valhalla encoded-polyline decoder. precision: 1e5 standard, 1e6 for Valhalla.
enum Polyline {
    static func decode(_ encoded: String, precision: Double) -> [CLLocationCoordinate2D] {
        let scalars = Array(encoded.unicodeScalars)
        var index = 0
        var lat = 0
        var lon = 0
        var coordinates: [CLLocationCoordinate2D] = []

        func nextValue() -> Int {
            var shift = 0
            var result = 0
            var byte = 0
            repeat {
                guard index < scalars.count else { break }
                byte = Int(scalars[index].value) - 63
                index += 1
                result |= (byte & 0x1F) << shift
                shift += 5
            } while byte >= 0x20
            return (result & 1) != 0 ? ~(result >> 1) : (result >> 1)
        }

        while index < scalars.count {
            lat += nextValue()
            lon += nextValue()
            coordinates.append(CLLocationCoordinate2D(
                latitude: Double(lat) / precision,
                longitude: Double(lon) / precision
            ))
        }
        return coordinates
    }
}
