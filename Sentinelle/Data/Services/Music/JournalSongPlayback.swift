import Foundation
import MusicKit
import Observation

@MainActor
@Observable
final class JournalSongPlayback {
    private(set) var currentMomentID: UUID?
    private(set) var loadingMomentID: UUID?
    private var currentSongURL: URL?
    private let player = ApplicationMusicPlayer.shared

    /// A returned URL opens Apple Music when playback in this app is unavailable.
    func toggle(_ moment: JournalMoment) async -> URL? {
        guard loadingMomentID == nil, moment.kind == .song else { return nil }
        let query = JournalSongQuery(moment)
        if currentMomentID == moment.id, player.state.playbackStatus == .playing {
            player.pause()
            return nil
        }

        loadingMomentID = moment.id
        defer { loadingMomentID = nil }
        var fallback = query.searchURL
        do {
            if currentMomentID == moment.id, player.state.playbackStatus == .paused {
                fallback = currentSongURL ?? fallback
            } else {
                guard query.canIdentifyRecording else { return fallback }
                let authorization = await MusicAuthorization.request()
                try Task.checkCancellation()
                guard authorization == .authorized else { return fallback }
                guard let song = try await findSong(query) else { return fallback }
                fallback = song.url ?? fallback
                guard song.playParameters != nil else { return fallback }
                try Task.checkCancellation()
                player.queue = [song]
                currentSongURL = song.url
                currentMomentID = moment.id
            }
            try await player.play()
            return nil
        } catch {
            return Task.isCancelled ? nil : fallback
        }
    }

    private func findSong(_ query: JournalSongQuery) async throws -> Song? {
        var local = MusicLibrarySearchRequest(term: query.title, types: [Song.self])
        local.limit = 25
        if let library = try? await local.response(), let song = query.match(in: library.songs),
           song.playParameters != nil {
            return song
        }

        try Task.checkCancellation()
        var catalog = MusicCatalogSearchRequest(term: query.terms, types: [Song.self])
        catalog.limit = 25
        let results = try await catalog.response()
        try Task.checkCancellation()
        return query.match(in: results.songs)
    }
}

struct JournalSongQuery {
    let title: String
    let artist: String?
    let album: String?

    init(_ moment: JournalMoment) {
        title = moment.title
        if moment.songArtist != nil || moment.songAlbum != nil {
            artist = moment.songArtist
            album = moment.songAlbum
        } else {
            // Earlier entries combined artist and album in their display subtitle.
            let parts = moment.subtitle?.components(separatedBy: " · ") ?? []
            artist = parts.first
            album = parts.count > 1 ? parts.dropFirst().joined(separator: " · ") : nil
        }
    }

    var canIdentifyRecording: Bool { artist != nil || album != nil }

    var terms: String { [title, artist, album].compactMap { $0 }.joined(separator: " ") }

    var searchURL: URL? {
        var url = URLComponents(string: "https://music.apple.com/search")
        url?.queryItems = [URLQueryItem(name: "term", value: terms)]
        return url?.url
    }

    func match(in songs: MusicItemCollection<Song>) -> Song? {
        let recordings = songs.filter { song in
            matches(title: song.title, artist: song.artistName, album: song.albumTitle)
        }
        // When metadata describes multiple recordings, let the listener choose in Music.
        return recordings.count == 1 ? recordings.first : nil
    }

    func matches(title candidate: String, artist candidateArtist: String, album candidateAlbum: String?) -> Bool {
        guard canIdentifyRecording, title.localizedStandardCompare(candidate) == .orderedSame else { return false }
        if let artist, artist.localizedStandardCompare(candidateArtist) != .orderedSame { return false }
        if let album, candidateAlbum?.localizedStandardCompare(album) != .orderedSame { return false }
        return true
    }
}
