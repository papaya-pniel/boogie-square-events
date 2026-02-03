import SwiftUI

struct AdminView: View {
    @EnvironmentObject private var appState: AppState
    @State private var showExport: Bool = false

    var body: some View {
        List {
            Section("Session") {
                Text("Clips recorded: \(appState.session.clips.count)")
                Text("Participants: \(appState.session.participants.count)")
                Toggle("Kiosk Mode", isOn: $appState.kioskModeEnabled)
            }

            Section("Actions") {
                Button("Export Final Video") {
                    showExport = true
                }
                Button("Reset Session", role: .destructive) {
                    appState.resetSession()
                }
            }

            Section("Clips") {
                ForEach(appState.session.clips) { clip in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(clip.fileName)
                            .font(.headline)
                        Text(clip.createdAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Admin")
        .sheet(isPresented: $showExport) {
            ExportView()
        }
    }
}
