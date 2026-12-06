import SwiftUI

@main
struct SourceEaterApp: App {
    @StateObject private var store = FamilyStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(AppTheme.accent)
                .preferredColorScheme(.light)
        }
    }
}
