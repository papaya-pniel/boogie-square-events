import Foundation

final class ClipStore {
    static let clipsDirectory: URL = {
        let base = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let directory = base.appendingPathComponent("Clips", isDirectory: true)
        if !FileManager.default.fileExists(atPath: directory.path) {
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        return directory
    }()

    private let clipsFile = "clips.json"
    private let participantsFile = "participants.json"

    private var clipsURL: URL {
        Self.clipsDirectory.appendingPathComponent(clipsFile)
    }

    private var participantsURL: URL {
        Self.clipsDirectory.appendingPathComponent(participantsFile)
    }

    func loadClips() -> [Clip] {
        guard let data = try? Data(contentsOf: clipsURL) else { return [] }
        return (try? JSONDecoder().decode([Clip].self, from: data)) ?? []
    }

    func saveClips(_ clips: [Clip]) {
        guard let data = try? JSONEncoder().encode(clips) else { return }
        try? data.write(to: clipsURL, options: [.atomic])
    }

    func loadParticipants() -> [Participant] {
        guard let data = try? Data(contentsOf: participantsURL) else { return [] }
        return (try? JSONDecoder().decode([Participant].self, from: data)) ?? []
    }

    func saveParticipants(_ participants: [Participant]) {
        guard let data = try? JSONEncoder().encode(participants) else { return }
        try? data.write(to: participantsURL, options: [.atomic])
    }

    func clearAll() {
        let clips = loadClips()
        for clip in clips {
            try? FileManager.default.removeItem(at: clip.fileURL)
        }
        try? FileManager.default.removeItem(at: clipsURL)
        try? FileManager.default.removeItem(at: participantsURL)
    }
}
