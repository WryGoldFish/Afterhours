import SwiftUI

@main
struct AfterHours_2App: App {
    @StateObject private var ratingPreferences = RatingPreferences()
    @StateObject private var appViewModel = AppViewModel()
    @StateObject private var adManager = AdManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(ratingPreferences)
                .environmentObject(appViewModel)
                .environmentObject(adManager)
        }
    }
}
