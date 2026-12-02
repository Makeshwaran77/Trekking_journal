import SwiftUI
import SwiftData

struct RootView: View {
    @State private var auth = AuthService()
    @Environment(\.modelContext) private var context

    var body: some View {
        Group {
            if auth.isUnlocked {
                MainTabView()
            } else {
                AuthView(auth: auth)
            }
        }
        .task {
            if !auth.hasPIN { return }
            await auth.authenticate()
        }
        .tint(TrailTheme.forest)
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack { DashboardView() }
                .tabItem { Label("Home", systemImage: "house.fill") }
            NavigationStack { TrekListView() }
                .tabItem { Label("My Treks", systemImage: "mountain.2.fill") }
            NavigationStack { TrekFormView() }
                .tabItem { Label("Add Trek", systemImage: "plus.circle.fill") }
        }
    }
}