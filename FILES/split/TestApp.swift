import SwiftUI
import CoreML

@main
struct TestApp: App {
    @StateObject private var spotify = SpotifyController()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(spotify)
        }
    }
}


