import AVKit
import SwiftUI

struct ReviewClipView: View {
    let clip: Clip
    let onDecision: (Bool) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Review your clip")
                .font(.title2.bold())
                .foregroundColor(.white)
            VideoPlayer(player: AVPlayer(url: clip.fileURL))
                .frame(height: 360)
                .cornerRadius(16)
            HStack(spacing: 16) {
                Button("Redo") {
                    onDecision(false)
                }
                .buttonStyle(.bordered)
                Button("Looks Great") {
                    onDecision(true)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(Color.black.ignoresSafeArea())
    }
}
