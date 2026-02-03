# Boogie Square Events (iPad)

Native iPad dance photobooth app for recording 4-second clips, compiling a 4x4 grid video, and delivering the final video by email.

## Setup
- Install XcodeGen if needed: `brew install xcodegen`.
- Generate the Xcode project: `./generate-xcodeproj.sh`.
- Open `BoogieSquareEvents.xcodeproj` in Xcode.
- Replace `App/GoogleService-Info.plist` with your Firebase config.
- Add a `tutorial.mp4` asset to your app bundle for the 4-second tutorial playback.
- Ensure your `Info.plist` includes camera and microphone usage strings.

## Notes
- The Firebase integration is stubbed behind `canImport(Firebase*)` to compile without the SDK.
- The render pipeline uses AVFoundation to create a 4x4 grid with pattern sequencing.
