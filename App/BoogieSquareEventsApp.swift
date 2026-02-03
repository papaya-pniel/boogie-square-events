import SwiftUI
#if canImport(FirebaseCore)
import FirebaseCore
#endif

@main
struct BoogieSquareEventsApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .onAppear {
                    #if canImport(FirebaseCore)
                    FirebaseApp.configure()
                    #endif
                }
        }
    }
}
