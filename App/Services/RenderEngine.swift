import AVFoundation
import Foundation

final class RenderEngine {
    struct RenderConfiguration {
        let renderSize: CGSize
        let frameDuration: CMTime
        let patterns: [GridPattern]
    }

    func renderGridVideo(clips: [Clip],
                         outputURL: URL,
                         configuration: RenderConfiguration = RenderConfiguration(
                            renderSize: CGSize(width: 1920, height: 1920),
                            frameDuration: CMTime(value: 1, timescale: 30),
                            patterns: PatternSequencer.defaultPatterns()
                         ),
                         completion: @escaping (Result<URL, Error>) -> Void) {
        guard !clips.isEmpty else {
            completion(.failure(RenderError.noClips))
            return
        }

        let orderedClips = normalizeClips(clips, requiredCount: 16)
        let totalDuration = configuration.patterns.reduce(CMTime.zero) { partial, pattern in
            partial + CMTime(seconds: pattern.duration, preferredTimescale: 600)
        }

        let composition = AVMutableComposition()
        var trackInfos: [TrackInfo] = []

        for (index, clip) in orderedClips.enumerated() {
            let asset = AVAsset(url: clip.fileURL)
            guard let sourceTrack = asset.tracks(withMediaType: .video).first else { continue }
            guard let track = composition.addMutableTrack(withMediaType: .video,
                                                          preferredTrackID: kCMPersistentTrackID_Invalid) else { continue }
            insertLooped(assetTrack: sourceTrack, into: track, totalDuration: totalDuration)
            trackInfos.append(TrackInfo(index: index, track: track, naturalSize: sourceTrack.naturalSize))
        }

        let videoComposition = AVMutableVideoComposition()
        videoComposition.renderSize = configuration.renderSize
        videoComposition.frameDuration = configuration.frameDuration
        videoComposition.instructions = buildInstructions(trackInfos: trackInfos,
                                                          patterns: configuration.patterns,
                                                          renderSize: configuration.renderSize)

        if FileManager.default.fileExists(atPath: outputURL.path) {
            try? FileManager.default.removeItem(at: outputURL)
        }

        guard let exportSession = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
            completion(.failure(RenderError.exportUnavailable))
            return
        }
        exportSession.outputURL = outputURL
        exportSession.outputFileType = .mp4
        exportSession.videoComposition = videoComposition
        exportSession.exportAsynchronously {
            DispatchQueue.main.async {
                switch exportSession.status {
                case .completed:
                    completion(.success(outputURL))
                case .failed, .cancelled:
                    completion(.failure(exportSession.error ?? RenderError.exportFailed))
                default:
                    completion(.failure(RenderError.exportFailed))
                }
            }
        }
    }

    private func normalizeClips(_ clips: [Clip], requiredCount: Int) -> [Clip] {
        if clips.count >= requiredCount {
            return Array(clips.prefix(requiredCount))
        }
        var expanded = clips
        var index = 0
        while expanded.count < requiredCount, !clips.isEmpty {
            expanded.append(clips[index % clips.count])
            index += 1
        }
        return expanded
    }

    private func insertLooped(assetTrack: AVAssetTrack,
                              into compositionTrack: AVMutableCompositionTrack,
                              totalDuration: CMTime) {
        var inserted = CMTime.zero
        let assetDuration = assetTrack.timeRange.duration

        while inserted < totalDuration {
            let remaining = totalDuration - inserted
            let nextDuration = remaining < assetDuration ? remaining : assetDuration
            try? compositionTrack.insertTimeRange(CMTimeRange(start: .zero, duration: nextDuration),
                                                  of: assetTrack,
                                                  at: inserted)
            inserted = inserted + nextDuration
        }
    }

    private func buildInstructions(trackInfos: [TrackInfo],
                                   patterns: [GridPattern],
                                   renderSize: CGSize) -> [AVVideoCompositionInstructionProtocol] {
        var instructions: [AVMutableVideoCompositionInstruction] = []
        var currentStart = CMTime.zero
        let cellSize = CGSize(width: renderSize.width / 4, height: renderSize.height / 4)

        for pattern in patterns {
            let duration = CMTime(seconds: pattern.duration, preferredTimescale: 600)
            let instruction = AVMutableVideoCompositionInstruction()
            instruction.timeRange = CMTimeRange(start: currentStart, duration: duration)

            var layerInstructions: [AVMutableVideoCompositionLayerInstruction] = []
            for info in trackInfos {
                let layer = AVMutableVideoCompositionLayerInstruction(assetTrack: info.track)
                let frame = frameForIndex(info.index, cellSize: cellSize)
                let transform = CGAffineTransform(scaleX: cellSize.width / info.naturalSize.width,
                                                  y: cellSize.height / info.naturalSize.height)
                    .concatenating(CGAffineTransform(translationX: frame.origin.x, y: frame.origin.y))
                layer.setTransform(transform, at: currentStart)
                let isActive = pattern.activeIndices.contains(info.index)
                layer.setOpacity(isActive ? 1.0 : 0.0, at: currentStart)
                layerInstructions.append(layer)
            }
            instruction.layerInstructions = layerInstructions
            instructions.append(instruction)
            currentStart = currentStart + duration
        }

        return instructions
    }

    private func frameForIndex(_ index: Int, cellSize: CGSize) -> CGRect {
        let row = index / 4
        let col = index % 4
        return CGRect(x: CGFloat(col) * cellSize.width,
                      y: CGFloat(3 - row) * cellSize.height,
                      width: cellSize.width,
                      height: cellSize.height)
    }
}

private struct TrackInfo {
    let index: Int
    let track: AVMutableCompositionTrack
    let naturalSize: CGSize
}

enum RenderError: Error {
    case noClips
    case exportUnavailable
    case exportFailed
}
