import AVKit
import SwiftUI

struct KioskModeView: View {
    @EnvironmentObject private var appState: AppState
    @State private var step: KioskStep = .welcome
    @State private var latestClip: Clip?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            switch step {
            case .welcome:
                VStack(spacing: 24) {
                    Text("Boogie Square")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                    Text("Pick your vibe and record your 4-second moment.")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.8))
                    VStack(spacing: 12) {
                        Button("On yersel") {
                            appState.session.name = "On yersel"
                            appState.selectedTutorialName = "tutorial-on-yersel"
                            step = .tutorial
                        }
                        Button("Just the two of us") {
                            appState.session.name = "Just the two of us"
                            appState.selectedTutorialName = "tutorial-two-of-us"
                            step = .tutorial
                        }
                        Button("Group") {
                            appState.session.name = "Group"
                            appState.selectedTutorialName = "tutorial-group"
                            step = .tutorial
                        }
                        Button("Bride and groom") {
                            appState.session.name = "Bride and groom"
                            appState.selectedTutorialName = "tutorial-bride-groom"
                            step = .tutorial
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            case .tutorial:
                TutorialStepView(tutorialName: appState.selectedTutorialName) {
                    step = .record
                }
            case .record:
                RecordingView { result in
                    switch result {
                    case .success(let clip):
                        latestClip = clip
                        appState.appendClip(clip)
                        step = .review
                    case .failure:
                        step = .welcome
                    }
                }
            case .review:
                if let clip = latestClip {
                    ReviewClipView(clip: clip) { accepted in
                        step = accepted ? .email : .record
                    }
                } else {
                    EmptyView()
                        .onAppear {
                            step = .welcome
                        }
                }
            case .email:
                if let clip = latestClip {
                    EmailCaptureView { email in
                        appState.saveParticipantEmail(email, for: clip)
                        step = .thanks
                    }
                } else {
                    EmptyView()
                        .onAppear {
                            step = .welcome
                        }
                }
            case .thanks:
                VStack(spacing: 20) {
                    Text("Thanks for dancing!")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                    Text("Your video will be sent tonight.")
                        .foregroundColor(.white.opacity(0.8))
                    Button("Record Another") {
                        latestClip = nil
                        step = .welcome
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
}

enum KioskStep {
    case welcome
    case tutorial
    case record
    case review
    case email
    case thanks
}
