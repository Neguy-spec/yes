import SwiftUI

@main
struct TestApp: App {
    @StateObject private var spotify = SpotifyController()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(spotify)
                .tint(RahhStyle.accent)
        }
    }
}
