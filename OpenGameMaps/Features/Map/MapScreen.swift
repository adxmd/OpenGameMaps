import MapLibre
import MapLibreSwiftDSL
import MapLibreSwiftUI
import SwiftUI
import UIKit

struct MapScreen: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var viewModel = MapViewModel()
    @StateObject private var locationService = LocationService()
    @StateObject private var waypointService = WaypointService()
    @StateObject private var searchVM = SearchViewModel()
    @StateObject private var routingService = RoutingService()
    @State private var hasCenteredOnUser = false
    @State private var showingSearch = false

    private var palette: ThemePalette { appState.activeTheme.palette }

    var body: some View {
        ZStack {
            map
            controls
        }
        .task {
            viewModel.apply(theme: appState.activeTheme)
            locationService.requestWhenInUseAuthorization()
        }
        .onChange(of: appState.activeTheme) { _, newValue in
            viewModel.apply(theme: newValue)
        }
        .onChange(of: locationService.location != nil) { _, hasFix in
            guard hasFix else { return }
            if !hasCenteredOnUser {
                hasCenteredOnUser = true
                viewModel.recenterOnUser()
            }
            refreshRoute()
        }
        .sheet(isPresented: $showingSearch) {
            SearchSheet(searchVM: searchVM, palette: palette) { coordinate in
                waypointService.set(coordinate)
                viewModel.focus(on: coordinate)
                refreshRoute()
            }
        }
    }

    private var map: some View {
        MapView(styleURL: viewModel.styleURL, camera: $viewModel.camera) {
            if let waypoint = waypointService.waypoint {
                let waypointSource = ShapeSource(identifier: "ogm-waypoint") {
                    MLNPointFeature(coordinate: waypoint)
                }

                let routeCoords = routingService.route
                if routeCoords.count >= 2 {
                    let routeSource = ShapeSource(identifier: "ogm-route") {
                        MLNPolylineFeature(coordinates: routeCoords)
                    }
                    LineStyleLayer(identifier: "ogm-route-casing", source: routeSource)
                        .lineColor(.black)
                        .lineCap(.round)
                        .lineJoin(.round)
                        .lineWidth(
                            interpolatedBy: .zoomLevel,
                            curveType: .exponential,
                            parameters: NSExpression(forConstantValue: 1.5),
                            stops: NSExpression(forConstantValue: [10: 5, 16: 12])
                        )
                        .renderBelow(.symbols)
                    LineStyleLayer(identifier: "ogm-route-line", source: routeSource)
                        .lineColor(UIColor(palette.accentColor))
                        .lineCap(.round)
                        .lineJoin(.round)
                        .lineWidth(
                            interpolatedBy: .zoomLevel,
                            curveType: .exponential,
                            parameters: NSExpression(forConstantValue: 1.5),
                            stops: NSExpression(forConstantValue: [10: 3, 16: 7])
                        )
                        .renderBelow(.symbols)
                } else if let user = locationService.location?.coordinate {
                    // Faint straight line shown only while the road route is loading (or if it fails).
                    let bearingSource = ShapeSource(identifier: "ogm-bearing") {
                        MLNPolylineFeature(coordinates: [user, waypoint])
                    }
                    LineStyleLayer(identifier: "ogm-bearing-line", source: bearingSource)
                        .lineColor(UIColor(palette.accentColor.opacity(0.5)))
                        .lineCap(.round)
                        .lineJoin(.round)
                        .lineDashPattern([2, 2])
                        .lineWidth(
                            interpolatedBy: .zoomLevel,
                            curveType: .exponential,
                            parameters: NSExpression(forConstantValue: 1.5),
                            stops: NSExpression(forConstantValue: [10: 2, 16: 5])
                        )
                        .renderBelow(.symbols)
                }

                CircleStyleLayer(identifier: "ogm-waypoint-halo", source: waypointSource)
                    .radius(11)
                    .color(UIColor(palette.accentColor))
                    .strokeWidth(2)
                    .strokeColor(.black)
                SymbolStyleLayer(identifier: "ogm-waypoint-pin", source: waypointSource)
                    .iconImage(UIImage(systemName: "mappin")!.withRenderingMode(.alwaysTemplate))
                    .iconColor(.black)
            }
        }
        .mapUserAnnotationStyle(
            MapUserAnnotationStyle(
                haloFillColor: palette.accentColor,
                puckArrowFillColor: palette.accentColor,
                puckFillColor: palette.accentColor,
                puckShadowColor: .black
            )
        )
        .onLongPressMapGesture { context in
            guard context.state == .began else { return }
            waypointService.set(context.coordinate)
            refreshRoute()
        }
        .ignoresSafeArea()
    }

    private var controls: some View {
        VStack {
            HStack(alignment: .top) {
                searchButton
                Spacer()
                if waypointService.waypoint != nil {
                    clearButton
                }
            }
            Spacer()
            HStack {
                Spacer()
                recenterButton
            }
        }
        .padding(16)
    }

    private var searchButton: some View {
        Button {
            showingSearch = true
        } label: {
            Label("Search", systemImage: "magnifyingglass")
                .font(.callout.weight(.semibold))
                .foregroundStyle(palette.onSurfaceColor)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(palette.surfaceColor.opacity(0.95), in: Capsule())
                .overlay(Capsule().strokeBorder(palette.accentColor.opacity(0.4), lineWidth: 1))
                .shadow(radius: 4)
        }
    }

    private var clearButton: some View {
        Button {
            waypointService.clear()
            routingService.clear()
        } label: {
            Image(systemName: "xmark")
                .font(.callout.weight(.bold))
                .foregroundStyle(palette.onSurfaceColor)
                .padding(12)
                .background(palette.surfaceColor.opacity(0.95), in: Circle())
                .overlay(Circle().strokeBorder(palette.accentColor.opacity(0.4), lineWidth: 1))
                .shadow(radius: 4)
        }
        .accessibilityLabel("Clear waypoint")
    }

    private var recenterButton: some View {
        Button {
            viewModel.recenterOnUser()
        } label: {
            Image(systemName: "location.fill")
                .font(.title2)
                .foregroundStyle(palette.accentColor)
                .padding(12)
                .background(palette.surfaceColor, in: Circle())
                .overlay(Circle().strokeBorder(palette.accentColor.opacity(0.4), lineWidth: 1))
                .shadow(radius: 4)
        }
        .accessibilityLabel("Center on my location")
    }

    private func refreshRoute() {
        routingService.updateRoute(from: locationService.location?.coordinate, to: waypointService.waypoint)
    }
}
