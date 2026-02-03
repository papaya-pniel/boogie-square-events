import AVFoundation
import CoreVideo
import Foundation

final class CameraRecorder: NSObject, ObservableObject {
    @Published var isRecording: Bool = false
    @Published var previewLayer: AVCaptureVideoPreviewLayer?
    @Published var isReady: Bool = false
    @Published var isSimulator: Bool = false

    private let session = AVCaptureSession()
    private let output = AVCaptureMovieFileOutput()
    private var isConfigured: Bool = false

    override init() {
        super.init()
#if targetEnvironment(simulator)
        isSimulator = true
#else
        isSimulator = false
#endif
        configureSession()
    }

    func startSession() {
        guard isConfigured, !session.isRunning else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            self.session.startRunning()
        }
    }

    func stopSession() {
        guard session.isRunning else { return }
        session.stopRunning()
    }

    func recordClip(duration: TimeInterval, completion: @escaping (Result<URL, Error>) -> Void) {
        guard isConfigured else {
            if isSimulator {
                recordSimulatedClip(duration: duration, completion: completion)
            } else {
                completion(.failure(CameraRecorderError.notConfigured))
            }
            return
        }
        guard let connection = output.connection(with: .video), connection.isActive, connection.isEnabled else {
            if isSimulator {
                recordSimulatedClip(duration: duration, completion: completion)
            } else {
                completion(.failure(CameraRecorderError.noActiveConnection))
            }
            return
        }
        let fileName = "clip-\(UUID().uuidString).mov"
        let url = ClipStore.clipsDirectory.appendingPathComponent(fileName)
        let recordingDelegate = RecordingDelegate { result in
            DispatchQueue.main.async {
                self.isRecording = false
                completion(result)
            }
        }
        output.startRecording(to: url, recordingDelegate: recordingDelegate)
        isRecording = true

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            if self.output.isRecording {
                self.output.stopRecording()
            }
        }
    }

    private func recordSimulatedClip(duration: TimeInterval,
                                     completion: @escaping (Result<URL, Error>) -> Void) {
        let outputURL = ClipStore.clipsDirectory.appendingPathComponent("sim-\(UUID().uuidString).mp4")
        if FileManager.default.fileExists(atPath: outputURL.path) {
            try? FileManager.default.removeItem(at: outputURL)
        }

        if let tutorialURL = Bundle.main.url(forResource: "tutorial", withExtension: "mp4") {
            let asset = AVAsset(url: tutorialURL)
            guard let export = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetHighestQuality) else {
                completion(.failure(CameraRecorderError.exportUnavailable))
                return
            }
            export.outputURL = outputURL
            export.outputFileType = .mp4
            export.timeRange = CMTimeRange(start: .zero,
                                           duration: CMTime(seconds: duration, preferredTimescale: 600))
            export.exportAsynchronously {
                DispatchQueue.main.async {
                    if export.status == .completed {
                        completion(.success(outputURL))
                    } else {
                        completion(.failure(export.error ?? CameraRecorderError.exportFailed))
                    }
                }
            }
        } else {
            generatePlaceholderClip(outputURL: outputURL, duration: duration, completion: completion)
        }
    }

    private func generatePlaceholderClip(outputURL: URL,
                                         duration: TimeInterval,
                                         completion: @escaping (Result<URL, Error>) -> Void) {
        let size = CGSize(width: 720, height: 1280)
        let fps: Int32 = 30
        let totalFrames = Int(duration * Double(fps))

        guard let writer = try? AVAssetWriter(outputURL: outputURL, fileType: .mp4) else {
            completion(.failure(CameraRecorderError.exportUnavailable))
            return
        }
        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: size.width,
            AVVideoHeightKey: size.height
        ]
        let input = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        input.expectsMediaDataInRealTime = false

        let attributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
            kCVPixelBufferWidthKey as String: Int(size.width),
            kCVPixelBufferHeightKey as String: Int(size.height)
        ]
        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input,
                                                           sourcePixelBufferAttributes: attributes)

        guard writer.canAdd(input) else {
            completion(.failure(CameraRecorderError.exportUnavailable))
            return
        }
        writer.add(input)

        writer.startWriting()
        writer.startSession(atSourceTime: .zero)

        let queue = DispatchQueue(label: "simulated.clip.writer")
        input.requestMediaDataWhenReady(on: queue) {
            var frameCount = 0
            while input.isReadyForMoreMediaData && frameCount < totalFrames {
                let time = CMTime(value: CMTimeValue(frameCount), timescale: fps)
                if let buffer = self.makePixelBuffer(size: size, gray: 24) {
                    adaptor.append(buffer, withPresentationTime: time)
                }
                frameCount += 1
            }
            if frameCount >= totalFrames {
                input.markAsFinished()
                writer.finishWriting {
                    DispatchQueue.main.async {
                        if writer.status == .completed {
                            completion(.success(outputURL))
                        } else {
                            completion(.failure(writer.error ?? CameraRecorderError.exportFailed))
                        }
                    }
                }
            }
        }
    }

    private func makePixelBuffer(size: CGSize, gray: UInt8) -> CVPixelBuffer? {
        var buffer: CVPixelBuffer?
        let status = CVPixelBufferCreate(kCFAllocatorDefault,
                                         Int(size.width),
                                         Int(size.height),
                                         kCVPixelFormatType_32ARGB,
                                         nil,
                                         &buffer)
        guard status == kCVReturnSuccess, let pixelBuffer = buffer else { return nil }
        CVPixelBufferLockBaseAddress(pixelBuffer, [])
        if let base = CVPixelBufferGetBaseAddress(pixelBuffer) {
            let bytesPerRow = CVPixelBufferGetBytesPerRow(pixelBuffer)
            let height = CVPixelBufferGetHeight(pixelBuffer)
            memset(base, Int32(gray), bytesPerRow * height)
        }
        CVPixelBufferUnlockBaseAddress(pixelBuffer, [])
        return pixelBuffer
    }

    private func configureSession() {
        session.beginConfiguration()
        session.sessionPreset = .high

        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let videoInput = try? AVCaptureDeviceInput(device: videoDevice),
              session.canAddInput(videoInput) else {
            session.commitConfiguration()
            return
        }
        session.addInput(videoInput)

        if let audioDevice = AVCaptureDevice.default(for: .audio),
           let audioInput = try? AVCaptureDeviceInput(device: audioDevice),
           session.canAddInput(audioInput) {
            session.addInput(audioInput)
        }

        if session.canAddOutput(output) {
            session.addOutput(output)
        }

        session.commitConfiguration()
        isConfigured = true
        isReady = true

        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        previewLayer = preview
    }
}

private final class RecordingDelegate: NSObject, AVCaptureFileOutputRecordingDelegate {
    private let completion: (Result<URL, Error>) -> Void

    init(completion: @escaping (Result<URL, Error>) -> Void) {
        self.completion = completion
    }

    func fileOutput(_ output: AVCaptureFileOutput,
                    didFinishRecordingTo outputFileURL: URL,
                    from connections: [AVCaptureConnection],
                    error: Error?) {
        if let error {
            completion(.failure(error))
        } else {
            completion(.success(outputFileURL))
        }
    }
}

enum CameraRecorderError: LocalizedError {
    case notConfigured
    case noActiveConnection
    case simulatorMissingTutorial
    case exportUnavailable
    case exportFailed

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "Camera not available on this device."
        case .noActiveConnection:
            return "Camera connection is unavailable."
        case .simulatorMissingTutorial:
            return "Simulator needs tutorial.mp4 in the app bundle."
        case .exportUnavailable:
            return "Unable to export simulated clip."
        case .exportFailed:
            return "Simulated clip export failed."
        }
    }
}
