import Foundation

/// A durable value snapshot of information explicitly shared through Journaling Suggestions.
/// Apple framework objects and temporary media URLs never enter the persisted payload.
struct JournalMoment: Identifiable, Codable, Equatable, Sendable {
    enum Kind: String, Codable, Sendable {
        case reflection, location, workout, song, podcast, contact, stateOfMind, motion, event, media, other

        init(from decoder: Decoder) throws {
            let value = try decoder.singleValueContainer().decode(String.self)
            self = Self(rawValue: value) ?? .other
        }
    }

    struct Coordinate: Codable, Equatable, Sendable {
        var latitude: Double
        var longitude: Double

        var isValid: Bool {
            latitude.isFinite && longitude.isFinite
                && (-90...90).contains(latitude) && (-180...180).contains(longitude)
        }
    }

    struct Metrics: Codable, Equatable, Sendable {
        var durationSeconds: Double?
        var distanceMeters: Double?
        var energyKilocalories: Double?
        var averageHeartRate: Double?
        var steps: Int?
        var workoutActivityType: UInt?
    }

    /// Raw HealthKit values preserve the user's own report without guessing an app mood.
    struct StateOfMind: Codable, Equatable, Sendable {
        var valence: Double
        var kind: Int
        var classification: Int
        var labels: [Int]
        var associations: [Int]
    }

    var id: UUID = UUID()
    var kind: Kind
    var title: String
    var subtitle: String?
    var date: Date?
    var endDate: Date?
    var coordinate: Coordinate?
    var route: [Coordinate]?
    var metrics: Metrics?
    var reflectionPrompt: String?
    var stateOfMind: StateOfMind?
    var artworkData: Data?
    var isEventHost: Bool?
    var isWorkLocation: Bool?
    var songArtist: String?
    var songAlbum: String?
    var sharedItemID: UUID?

    /// Importing an already shared moment should not duplicate it solely because of a new UUID.
    func hasSameContent(as other: JournalMoment) -> Bool {
        var candidate = other
        candidate.id = id
        // Legacy songs carry the same artist/album display subtitle without separate fields.
        if kind == .song && (songArtist == nil && songAlbum == nil ||
                             candidate.songArtist == nil && candidate.songAlbum == nil) {
            candidate.songArtist = songArtist
            candidate.songAlbum = songAlbum
        }
        return self == candidate
    }
}
