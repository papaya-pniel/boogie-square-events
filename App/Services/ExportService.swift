import Foundation

struct ExportResult {
    let localURL: URL
    let uploadedURL: URL?
}

final class ExportService {
    private let renderEngine = RenderEngine()
    private let firebaseService = FirebaseService()

    func exportSession(clips: [Clip],
                       completion: @escaping (Result<ExportResult, Error>) -> Void) {
        let outputURL = ClipStore.clipsDirectory.appendingPathComponent("BoogieSquareFinal-\(UUID().uuidString).mp4")
        renderEngine.renderGridVideo(clips: clips, outputURL: outputURL) { result in
            switch result {
            case .success(let url):
                self.firebaseService.uploadFinalVideo(localURL: url) { uploadResult in
                    switch uploadResult {
                    case .success(let remoteURL):
                        completion(.success(ExportResult(localURL: url, uploadedURL: remoteURL)))
                    case .failure:
                        completion(.success(ExportResult(localURL: url, uploadedURL: nil)))
                    }
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }

    func triggerEmailDelivery(for session: Session, finalVideoURL: URL?) {
        firebaseService.triggerEmailDelivery(for: session, finalVideoURL: finalVideoURL)
    }
}
