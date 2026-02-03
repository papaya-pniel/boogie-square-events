import AVFoundation
import SwiftUI

final class TutorialPlayer: ObservableObject {
    @Published var player: AVPlayer?

    func loadTutorial(named name: String) {
        guard let url = Bundle.main.url(forResource: name, withExtension: "mp4") else {
            player = nil
            return
        }
        player = AVPlayer(url: url)
    }

    func play() {
        player?.seek(to: .zero)
        player?.play()
    }

    func stop() {
        player?.pause()
        player?.seek(to: .zero)
    }
}
