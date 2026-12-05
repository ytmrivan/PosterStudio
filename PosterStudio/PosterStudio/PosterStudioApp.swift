import SwiftUI

@main
struct PosterStudioApp: App {
    @StateObject private var library = WallpaperLibrary()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(library)
                .preferredColorScheme(.dark)
        }
    }
}