#if canImport(JournalingSuggestions)
import Foundation
import HealthKit
import JournalingSuggestions

@MainActor
protocol JournalSuggestionImporting {
    func importSuggestion(_ suggestion: JournalingSuggestion) async throws -> JournalSuggestionImport
}

/// Extracts only what the picker explicitly shares, without creating or changing a SwiftData model.
@MainActor
struct SystemJournalSuggestionImporter: JournalSuggestionImporting {
    private let maximumImageCount: Int
    private let importer: JournalSuggestionImporter

    init(maximumImageCount: Int = 20, importer: JournalSuggestionImporter = .init()) {
        self.maximumImageCount = maximumImageCount
        self.importer = importer
    }

    func importSuggestion(_ suggestion: JournalingSuggestion) async throws -> JournalSuggestionImport {
        var content = JournalSuggestionContent(title: suggestion.title, date: suggestion.date?.start)
        try await appendPhotos(from: suggestion, to: &content)
        try await appendLocations(from: suggestion, to: &content)
        try await appendWorkouts(from: suggestion, to: &content)
        try await appendListeningMoments(from: suggestion, to: &content)
        try await appendPersonalMoments(from: suggestion, to: &content)

        if #available(iOS 26.0, *) {
            try await appendEvents(from: suggestion, to: &content)
        }
        if content.moments.isEmpty {
            content.moments.append(.init(
                value: JournalMoment(kind: .other, title: suggestion.title, date: suggestion.date?.start),
                artworkURL: nil
            ))
            if content.photoURLs.isEmpty {
                content.warnings.append(String(localized: "Ce moment ne contient pas de contenu compatible. Son titre et sa date ont été conservés."))
            }
        }
        return try await importer.importContent(content, maximumImageCount: maximumImageCount)
    }

    private func appendPhotos(
        from suggestion: JournalingSuggestion,
        to content: inout JournalSuggestionContent
    ) async throws {
        try Task.checkCancellation()
        let photos = await suggestion.content(forType: JournalingSuggestion.Photo.self)
        content.photoURLs.append(contentsOf: photos.map(\.photo))
        let livePhotos = await suggestion.content(forType: JournalingSuggestion.LivePhoto.self)
        content.photoURLs.append(contentsOf: livePhotos.map(\.image))
        if !livePhotos.isEmpty {
            content.warnings.append(String(localized: "Les Live Photos sont ajoutées comme photos fixes ; leur animation n’est pas conservée."))
        }
        let videos = await suggestion.content(forType: JournalingSuggestion.Video.self)
        if !videos.isEmpty {
            content.warnings.append(String(localized: "Les vidéos de ce moment ne sont pas prises en charge et n’ont pas été ajoutées."))
        }
        try Task.checkCancellation()
    }

    private func appendLocations(
        from suggestion: JournalingSuggestion,
        to content: inout JournalSuggestionContent
    ) async throws {
        try Task.checkCancellation()
        var locations = await suggestion.content(forType: JournalingSuggestion.Location.self)
        let groups = await suggestion.content(forType: JournalingSuggestion.LocationGroup.self)
        locations.append(contentsOf: groups.flatMap(\.locations))
        for location in locations {
            let place = Self.nonEmpty(location.place)
            let city = Self.nonEmpty(location.city)
            var moment = JournalMoment(
                kind: .location,
                title: place ?? city ?? String(localized: "Lieu partagé"),
                subtitle: place == nil || place == city ? nil : city,
                date: location.date,
                coordinate: location.location.map {
                    .init(latitude: $0.coordinate.latitude, longitude: $0.coordinate.longitude)
                }
            )
            if #available(iOS 26.0, *) { moment.isWorkLocation = location.isWorkLocation }
            content.moments.append(.init(value: moment, artworkURL: nil))
        }
        try Task.checkCancellation()
    }

    private func appendWorkouts(
        from suggestion: JournalingSuggestion,
        to content: inout JournalSuggestionContent
    ) async throws {
        try Task.checkCancellation()
        var workouts = await suggestion.content(forType: JournalingSuggestion.Workout.self)
        let groups = await suggestion.content(forType: JournalingSuggestion.WorkoutGroup.self)
        workouts.append(contentsOf: groups.flatMap(\.workouts))
        for workout in workouts {
            let details = workout.details
            var title = String(localized: "Activité physique")
            if #available(iOS 26.0, *), let name = Self.nonEmpty(details?.localizedName) { title = name }
            let metrics = JournalMoment.Metrics(
                durationSeconds: details?.date?.duration,
                distanceMeters: details?.distance?.doubleValue(for: .meter()),
                energyKilocalories: details?.activeEnergyBurned?.doubleValue(for: .kilocalorie()),
                averageHeartRate: details?.averageHeartRate?.doubleValue(for: HKUnit.count().unitDivided(by: .minute())),
                workoutActivityType: details?.activityType.rawValue
            )
            let moment = JournalMoment(
                kind: .workout,
                title: title,
                date: details?.date?.start,
                endDate: details?.date?.end,
                route: workout.route?.map { .init(latitude: $0.coordinate.latitude, longitude: $0.coordinate.longitude) },
                metrics: metrics
            )
            content.moments.append(.init(value: moment, artworkURL: workout.icon))
        }
        let activities = await suggestion.content(forType: JournalingSuggestion.MotionActivity.self)
        for activity in activities {
            let moment = JournalMoment(
                kind: .motion,
                title: String(localized: "Activité du moment"),
                date: activity.date?.start,
                endDate: activity.date?.end,
                metrics: .init(durationSeconds: activity.date?.duration, steps: activity.steps)
            )
            content.moments.append(.init(value: moment, artworkURL: activity.icon))
        }
        try Task.checkCancellation()
    }

    private func appendListeningMoments(
        from suggestion: JournalingSuggestion,
        to content: inout JournalSuggestionContent
    ) async throws {
        try Task.checkCancellation()
        let songs = await suggestion.content(forType: JournalingSuggestion.Song.self)
        for song in songs {
            content.moments.append(.init(
                value: JournalMoment(
                    kind: .song,
                    title: Self.nonEmpty(song.song) ?? String(localized: "Musique"),
                    subtitle: Self.joined(song.artist, song.album),
                    date: song.date
                ),
                artworkURL: song.artwork
            ))
        }
        let podcasts = await suggestion.content(forType: JournalingSuggestion.Podcast.self)
        for podcast in podcasts {
            content.moments.append(.init(
                value: JournalMoment(
                    kind: .podcast,
                    title: Self.nonEmpty(podcast.episode) ?? Self.nonEmpty(podcast.show) ?? String(localized: "Podcast"),
                    subtitle: Self.nonEmpty(podcast.episode) == nil ? nil : Self.nonEmpty(podcast.show),
                    date: podcast.date
                ),
                artworkURL: podcast.artwork
            ))
        }
        if #available(iOS 18.0, *) {
            let media = await suggestion.content(forType: JournalingSuggestion.GenericMedia.self)
            for item in media {
                content.moments.append(.init(
                    value: JournalMoment(
                        kind: .media,
                        title: Self.nonEmpty(item.title) ?? String(localized: "Média écouté"),
                        subtitle: Self.joined(item.artist, item.album),
                        date: item.date
                    ),
                    artworkURL: item.appIcon
                ))
            }
        }
        try Task.checkCancellation()
    }

    private func appendPersonalMoments(
        from suggestion: JournalingSuggestion,
        to content: inout JournalSuggestionContent
    ) async throws {
        try Task.checkCancellation()
        let contacts = await suggestion.content(forType: JournalingSuggestion.Contact.self)
        for contact in contacts {
            content.moments.append(.init(
                value: JournalMoment(kind: .contact, title: contact.name),
                artworkURL: contact.photo
            ))
        }
        if #available(iOS 18.0, *) {
            let reflections = await suggestion.content(forType: JournalingSuggestion.Reflection.self)
            for reflection in reflections {
                content.moments.append(.init(
                    value: JournalMoment(
                        kind: .reflection,
                        title: String(localized: "Réflexion"),
                        reflectionPrompt: reflection.prompt
                    ),
                    artworkURL: nil
                ))
            }
            let states = await suggestion.content(forType: JournalingSuggestion.StateOfMind.self)
            for item in states {
                let state = item.state
                let snapshot = JournalMoment.StateOfMind(
                    valence: state.valence,
                    kind: state.kind.rawValue,
                    classification: state.valenceClassification.rawValue,
                    labels: state.labels.map(\.rawValue),
                    associations: state.associations.map(\.rawValue)
                )
                content.moments.append(.init(
                    value: JournalMoment(
                        kind: .stateOfMind,
                        title: String(localized: "État d’esprit partagé"),
                        date: state.startDate,
                        stateOfMind: snapshot
                    ),
                    artworkURL: item.icon
                ))
            }
        }
        try Task.checkCancellation()
    }

    @available(iOS 26.0, *)
    private func appendEvents(
        from suggestion: JournalingSuggestion,
        to content: inout JournalSuggestionContent
    ) async throws {
        try Task.checkCancellation()
        let events = await suggestion.content(forType: JournalingSuggestion.EventPoster.self)
        for event in events {
            content.moments.append(.init(
                value: JournalMoment(
                    kind: .event,
                    title: Self.nonEmpty(String(event.title.characters)) ?? String(localized: "Événement"),
                    subtitle: Self.nonEmpty(event.placeName),
                    date: event.eventStart,
                    endDate: event.eventEnd,
                    isEventHost: event.isHost
                ),
                artworkURL: event.image
            ))
        }
        try Task.checkCancellation()
    }

    private static func nonEmpty(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private static func joined(_ values: String?...) -> String? {
        let result = values.compactMap(nonEmpty).joined(separator: " · ")
        return result.isEmpty ? nil : result
    }
}
#endif
