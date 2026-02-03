import Foundation

final class FirebaseService {
    func uploadClip(localURL: URL, completion: @escaping (Result<URL, Error>) -> Void) {
        #if canImport(FirebaseStorage)
        completion(.failure(FirebaseServiceError.notImplemented))
        #else
        completion(.failure(FirebaseServiceError.sdkMissing))
        #endif
    }

    func uploadFinalVideo(localURL: URL, completion: @escaping (Result<URL, Error>) -> Void) {
        #if canImport(FirebaseStorage)
        completion(.failure(FirebaseServiceError.notImplemented))
        #else
        completion(.failure(FirebaseServiceError.sdkMissing))
        #endif
    }

    func triggerEmailDelivery(for session: Session, finalVideoURL: URL?) {
        // Placeholder for Cloud Function trigger. Implement once Firebase is configured.
    }
}

enum FirebaseServiceError: Error {
    case sdkMissing
    case notImplemented
}
