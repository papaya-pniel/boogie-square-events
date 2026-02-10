import Photos
import SwiftUI

struct RecordingView: View {
    @StateObject private var recorder = CameraRecorder()
    @State private var countdown: Int = 3
    @State private var isCountingDown = false

    let onComplete: (Result<Clip, Error>) -> Void

    var body: some View {
        ZStack {
            CameraPreviewView(previewLayer: recorder.previewLayer)
                .ignoresSafeArea()
            VStack {
                Spacer()
                if !recorder.isReady && recorder.isSimulator {
                    Text("Simulator mode: using tutorial video.")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.bottom, 8)
                } else if !recorder.isReady {
                    Text("Camera not available on this device.")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.bottom, 8)
                }
                if isCountingDown {
                    Text("\(countdown)")
                        .font(.system(size: 80, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.bottom, 24)
                }
                Button(recorder.isRecording ? "Recording..." : "Start 4s Recording") {
                    startCountdown()
                }
                .buttonStyle(.borderedProminent)
                .disabled(recorder.isRecording || isCountingDown || (!recorder.isReady && !recorder.isSimulator))
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            recorder.startSession()
        }
        .onDisappear {
            recorder.stopSession()
        }
    }

    private func startCountdown() {
        isCountingDown = true
        countdown = 3
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            countdown -= 1
            if countdown <= 0 {
                timer.invalidate()
                isCountingDown = false
                startRecording()
            }
        }
    }

    private func startRecording() {
        recorder.recordClip(duration: 4.0) { result in
            switch result {
            case .success(let url):
                saveClipToCameraRoll(url)
                let clip = Clip(id: UUID(),
                                fileName: url.lastPathComponent,
                                createdAt: Date(),
                                duration: 4.0,
                                participantName: nil)
                onComplete(.success(clip))
            case .failure(let error):
                onComplete(.failure(error))
            }
        }
    }

    private func saveClipToCameraRoll(_ url: URL) {
        let saveAction = {
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
            })
        }

        let status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        switch status {
        case .authorized, .limited:
            saveAction()
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { newStatus in
                if newStatus == .authorized || newStatus == .limited {
                    saveAction()
                }
            }
        default:
            break
        }
    }
}
