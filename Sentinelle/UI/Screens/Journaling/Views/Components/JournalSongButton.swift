import MusicKit
import SwiftUI

struct JournalSongButton<Label: View>: View {
    let moment: JournalMoment
    private let label: () -> Label
    @Environment(AppDependencies.self) private var dependencies
    @Environment(\.openURL) private var openURL
    @ObservedObject private var playerState = ApplicationMusicPlayer.shared.state
    @State private var request: Task<Void, Never>?
    @State private var cannotOpenMusic = false

    init(moment: JournalMoment, @ViewBuilder label: @escaping () -> Label) {
        self.moment = moment
        self.label = label
    }

    var body: some View {
        let playback = dependencies.journalSongPlayback
        let isPlaying = playback.currentMomentID == moment.id && playerState.playbackStatus == .playing
        Button {
            request = Task {
                let fallback = await playback.toggle(moment)
                if let fallback, !Task.isCancelled {
                    openURL(fallback) { accepted in cannotOpenMusic = !accepted }
                }
            }
        } label: {
            label()
                .contentShape(Rectangle())
                .overlay(alignment: .bottomTrailing) {
                    Group {
                        if playback.loadingMomentID == moment.id {
                            ProgressView()
                        } else {
                            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        }
                    }
                    .font(.subheadline)
                    .frame(width: 36, height: 36)
                    .background(.regularMaterial, in: Circle())
                    .padding(4)
                }
        }
        .buttonStyle(.plain)
        .disabled(playback.loadingMomentID != nil)
        .accessibilityLabel(Text(moment.title))
        .accessibilityValue(Text(moment.subtitle ?? ""))
        .accessibilityHint(isPlaying ? Text("Mettre en pause") : Text("Écouter le morceau"))
        .onDisappear { request?.cancel() }
        .alert("Apple Music est indisponible.", isPresented: $cannotOpenMusic) {
            Button("OK", role: .cancel) {}
        }
    }
}
