import SwiftUI

struct ExportView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @State private var statusMessage: String = "Ready to export"
    @State private var isRunning: Bool = false

    var body: some View {
        VStack(spacing: 24) {
            Text("Final Video Export")
                .font(.title2.bold())
            Text(statusMessage)
                .foregroundColor(.secondary)
            if isRunning {
                ProgressView()
            }
            HStack(spacing: 16) {
                Button("Close") {
                    dismiss()
                }
                .buttonStyle(.bordered)
                Button("Start Export") {
                    startExport()
                }
                .buttonStyle(.borderedProminent)
                .disabled(isRunning || appState.session.clips.isEmpty)
            }
        }
        .padding(32)
    }

    private func startExport() {
        isRunning = true
        statusMessage = "Rendering grid video..."
        appState.exportService.exportSession(clips: appState.session.clips) { result in
            isRunning = false
            switch result {
            case .success(let exportResult):
                statusMessage = "Exported to \(exportResult.localURL.lastPathComponent)"
                appState.exportResult = exportResult
                appState.exportService.triggerEmailDelivery(for: appState.session,
                                                           finalVideoURL: exportResult.uploadedURL)
            case .failure(let error):
                statusMessage = "Export failed: \(error.localizedDescription)"
            }
        }
    }
}
