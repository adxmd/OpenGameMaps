import SwiftUI

@main
struct OpenGameMapsApp: App {
    @StateObject private var appState = AppState.shared

    var body: some Scene {
        WindowGroup {
            MapScreen()
                .environmentObject(appState)
        }
    }
}
