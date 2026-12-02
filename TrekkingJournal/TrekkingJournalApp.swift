import SwiftUI
import SwiftData

@main
struct TrekkingJournalApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: Trek.self)
    }
}