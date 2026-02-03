import Foundation

@MainActor
final class AppState: ObservableObject {
    @Published var session: Session = Session()
    @Published var activeClip: Clip?
    @Published var kioskModeEnabled: Bool = true
    @Published var isExporting: Bool = false
    @Published var exportProgress: Double = 0
    @Published var exportResult: ExportResult?
    @Published var selectedTutorialName: String = "tutorial"

    let clipStore = ClipStore()
    let exportService = ExportService()

    init() {
        session.clips = clipStore.loadClips()
        session.participants = clipStore.loadParticipants()
    }

    func refreshFromDisk() {
        session.clips = clipStore.loadClips()
        session.participants = clipStore.loadParticipants()
    }

    func saveParticipantEmail(_ email: String, for clip: Clip) {
        let participant = Participant(id: UUID(), email: email, clipIds: [clip.id])
        session.participants.append(participant)
        clipStore.saveParticipants(session.participants)
    }

    func appendClip(_ clip: Clip) {
        session.clips.append(clip)
        clipStore.saveClips(session.clips)
    }

    func resetSession() {
        session = Session()
        clipStore.clearAll()
    }
}
