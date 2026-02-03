import Foundation

struct Session: Codable, Equatable {
    var id: UUID = UUID()
    var name: String = "Wedding Session"
    var createdAt: Date = Date()
    var clips: [Clip] = []
    var participants: [Participant] = []
}
