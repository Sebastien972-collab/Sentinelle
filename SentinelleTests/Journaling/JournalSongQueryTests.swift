import Foundation
import XCTest
@testable import Sentinelle

final class JournalSongQueryTests: XCTestCase {
    func testStoredArtistAndAlbumIdentifyTheRecording() {
        var moment = JournalMoment(kind: .song, title: "Lumière", subtitle: "Ancien sous-titre")
        moment.songArtist = "Écho"
        moment.songAlbum = "Paris (Live)"
        let query = JournalSongQuery(moment)
        XCTAssertTrue(query.matches(title: "Lumière", artist: "Écho", album: "Paris (Live)"))
        XCTAssertFalse(query.matches(title: "Lumière", artist: "Écho", album: "Studio"))
        XCTAssertFalse(query.matches(title: "Lumière", artist: "Autre artiste", album: "Paris (Live)"))
    }

    func testLegacySongUsesSavedSubtitleAndEncodesSearchTerms() throws {
        let moment = JournalMoment(kind: .song, title: "Toi & moi", subtitle: "L’artiste · Été")
        let query = JournalSongQuery(moment)
        let url = try XCTUnwrap(query.searchURL)
        let terms = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems?.first?.value
        XCTAssertEqual(url.host, "music.apple.com")
        XCTAssertEqual(terms, "Toi & moi L’artiste Été")
        XCTAssertTrue(query.matches(title: "Toi & moi", artist: "L’artiste", album: "Été"))
    }

    func testTitleAloneUsesAppleMusicSearchInsteadOfGuessingAnArtist() {
        let query = JournalSongQuery(JournalMoment(kind: .song, title: "Home"))
        XCTAssertFalse(query.canIdentifyRecording)
        XCTAssertFalse(query.matches(title: "Home", artist: "Artist", album: nil))
    }
}
