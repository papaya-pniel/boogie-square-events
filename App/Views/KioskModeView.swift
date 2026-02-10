import AVKit
import SwiftUI
import UIKit

struct KioskModeView: View {
    @EnvironmentObject private var appState: AppState
    @State private var step: KioskStep = .welcome
    @State private var latestClip: Clip?

    private let options: [DanceOption] = [
        DanceOption(title: "On yersel",
                    imageName: "On-Yerself",
                    sessionName: "On yersel",
                    tutorialName: "tutorial-on-yersel"),
        DanceOption(title: "Just the two of us",
                    imageName: "Two-of-Us",
                    sessionName: "Just the two of us",
                    tutorialName: "tutorial-two-of-us"),
        DanceOption(title: "Group",
                    imageName: "Group",
                    sessionName: "Group",
                    tutorialName: "tutorial-group")
    ]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            switch step {
            case .welcome:
                GeometryReader { geo in
                    let spacing: CGFloat = 24
                    let horizontalPadding: CGFloat = 48
                    let maxButtonSize: CGFloat = 260
                    let availableWidth = geo.size.width - (horizontalPadding * 2) - (spacing * 2)
                    let buttonSize = min(maxButtonSize, max(200, availableWidth / 3))

                    VStack(spacing: 24) {
                        Spacer(minLength: 24)
                        VStack(spacing: 8) {
                            Text("Boogie Square")
                                .font(.largeTitle.bold())
                                .foregroundColor(.white)
                            Text("Pick a vibe, watch the move, then record your 4-second clip.")
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                        }
                        .padding(.bottom, 12)

                        HStack(spacing: spacing) {
                            ForEach(options) { option in
                                HoverImageButton(title: option.title,
                                                 imageName: option.imageName,
                                                 size: buttonSize) {
                                    appState.session.name = option.sessionName
                                    appState.selectedTutorialName = option.tutorialName
                                    step = .tutorial
                                }
                            }
                        }
                        .padding(.horizontal, horizontalPadding)

                        Text("Tap a tile to start")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.7))
                            .padding(.top, 4)
                        Spacer(minLength: 24)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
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

private struct DanceOption: Identifiable {
    let id = UUID()
    let title: String
    let imageName: String
    let sessionName: String
    let tutorialName: String
}

private struct HoverImageButton: View {
    let title: String
    let imageName: String
    let size: CGFloat
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .bottom) {
                loadImage()
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipped()
                LinearGradient(colors: [.clear, .black.opacity(0.7)],
                               startPoint: .center,
                               endPoint: .bottom)
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.bottom, 12)
            }
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(isHovering ? 0.8 : 0.2), lineWidth: 2)
            )
            .scaleEffect(isHovering ? 1.05 : 1.0)
            .shadow(color: .black.opacity(isHovering ? 0.6 : 0.3), radius: 14, x: 0, y: 8)
            .animation(.easeInOut(duration: 0.15), value: isHovering)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovering = hovering
        }
    }

    private func loadImage() -> Image {
        if let uiImage = UIImage(named: imageName) {
            return Image(uiImage: uiImage)
        }
        if let url = Bundle.main.url(forResource: imageName, withExtension: "png", subdirectory: "buttons"),
           let uiImage = UIImage(contentsOfFile: url.path) {
            return Image(uiImage: uiImage)
        }
        if let url = Bundle.main.url(forResource: imageName, withExtension: "png"),
           let uiImage = UIImage(contentsOfFile: url.path) {
            return Image(uiImage: uiImage)
        }
        return Image(systemName: "photo")
    }
}
