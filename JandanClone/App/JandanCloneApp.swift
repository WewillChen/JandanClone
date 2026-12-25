import SwiftUI

@main
struct JandanCloneApp: App {
    @State private var store = JandanStore()

    var body: some Scene {
        WindowGroup {
            RootContentView()
                .environment(store)
                .preferredColorScheme(store.preferredColorScheme)
                .tint(JandanTheme.brandYellow)
        }
    }
}
