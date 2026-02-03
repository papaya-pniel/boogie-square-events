import AVKit
import SwiftUI

struct TutorialStepView: View {
    @StateObject private var tutorialPlayer = TutorialPlayer()
    let tutorialName: String
    let onComplete: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Watch the 4-second move")
                .font(.title2.bold())
                .foregroundColor(.white)
            if let player = tutorialPlayer.player {
                VideoPlayer(player: player)
                    .frame(height: 360)
                    .cornerRadius(16)
            } else {
                VStack(spacing: 12) {
                    Text("Tutorial video not found.")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("Add \(tutorialName).mp4 to the app bundle.")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
                .frame(height: 360)
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.08))
                .cornerRadius(16)
            }
            HStack(spacing: 16) {
                Button("Replay") {
                    tutorialPlayer.play()
                }
                .buttonStyle(.bordered)
                Button("I'm Ready") {
                    onComplete()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .onAppear {
            tutorialPlayer.loadTutorial(named: tutorialName)
            tutorialPlayer.play()
        }
        .onChange(of: tutorialName) { newValue in
            tutorialPlayer.loadTutorial(named: newValue)
            tutorialPlayer.play()
        }
        .onDisappear {
            tutorialPlayer.stop()
        }
    }
}
