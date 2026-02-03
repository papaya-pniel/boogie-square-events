import Foundation

struct Clip: Identifiable, Codable, Equatable {
    let id: UUID
    let fileName: String
    let createdAt: Date
    let duration: TimeInterval
    let participantName: String?

    var fileURL: URL {
        ClipStore.clipsDirectory.appendingPathComponent(fileName)
    }
}
