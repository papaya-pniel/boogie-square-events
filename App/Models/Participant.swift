import Foundation

struct Participant: Identifiable, Codable, Equatable {
    let id: UUID
    let email: String
    var clipIds: [UUID]
}
