import AVKit
import SwiftUI

/// Created only for the selected movie. Switching pages releases the player and its file.
struct JournalVideoPage: View {
    struct ShareableMovie {
        let id: UUID
        let url: URL
    }

    let video: JournalVideo
    @Binding var shareableMovie: ShareableMovie?
    @State private var playback: Playback?
    @State private var failed = false

    var body: some View {
        ZStack {
            Color.black
            if let playback {
                VideoPlayer(player: playback.player)
            } else if failed {
                ContentUnavailableView("Vidéo indisponible", systemImage: "video.slash")
                    .foregroundStyle(.white)
            } else {
                ProgressView().tint(.white)
            }
        }
        .task {
            failed = false
            do {
                let file = try await PlaybackFile.prepare(data: video.data, fileExtension: video.fileExtension)
                let asset = AVURLAsset(url: file.url)
                guard try await asset.load(.isPlayable) else { throw CocoaError(.fileReadCorruptFile) }
                try Task.checkCancellation()
                let player = AVPlayer(playerItem: AVPlayerItem(asset: asset))
                playback = Playback(file: file, player: player)
                shareableMovie = ShareableMovie(id: video.id, url: file.url)
                player.play()
            } catch {
                if !Task.isCancelled { failed = true }
            }
        }
        .onDisappear {
            playback?.player.pause()
            playback?.player.replaceCurrentItem(with: nil)
            if shareableMovie?.id == video.id { shareableMovie = nil }
            playback = nil
        }
    }

    private struct Playback {
        let file: PlaybackFile
        let player: AVPlayer
    }

    private final class PlaybackFile: Sendable {
        let url: URL

        private init(url: URL) { self.url = url }

        static func prepare(data: Data, fileExtension: String) async throws -> PlaybackFile {
            try Task.checkCancellation()
            let safeExtension = fileExtension.range(of: #"^[a-zA-Z0-9]{1,10}$"#, options: .regularExpression) != nil
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent(UUID().uuidString)
                .appendingPathExtension(safeExtension ? fileExtension : "mov")
            let file = PlaybackFile(url: url)
            try data.write(to: url, options: [.atomic, .completeFileProtection])
            try Task.checkCancellation()
            return file
        }

        deinit { try? FileManager.default.removeItem(at: url) }
    }
}
