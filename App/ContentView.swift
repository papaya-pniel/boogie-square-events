import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showAdmin: Bool = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            if appState.kioskModeEnabled {
                KioskModeView()
            } else {
                AdminView()
            }

            Button(action: { showAdmin.toggle() }) {
                Image(systemName: "gearshape.fill")
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Color.black.opacity(0.6))
                    .clipShape(Circle())
            }
            .padding()
            .sheet(isPresented: $showAdmin) {
                NavigationStack {
                    AdminView()
                }
            }
        }
    }
}
