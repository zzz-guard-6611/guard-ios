import SwiftUI

@main
struct GuardApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            CheckView()
                .tabItem { Label("体检", systemImage: "shield.lefthalf.filled") }
            WebPageView()
                .tabItem { Label("网页", systemImage: "globe") }
            WatchListView()
                .tabItem { Label("清单", systemImage: "list.bullet.rectangle") }
            AboutView()
                .tabItem { Label("关于", systemImage: "info.circle") }
        }
    }
}
