#if canImport(JournalingSuggestions)
import Foundation
import HealthKit
import JournalingSuggestions
import UIKit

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
        for item in suggestion.items {
            try Task.checkCancellation()
            var part = JournalSuggestionContent(title: suggestion.title, date: suggestion.date?.start)
            try await appendPhotos(from: item, to: &part)
            try await appendLocations(from: item, to: &part)
            try await appendWorkouts(from: item, to: &part)
            try await appendListeningMoments(from: item, to: &part)
            try await appendPersonalMoments(from: item, to: &part)
            if #available(iOS 26.0, *) {
                try await appendEvents(from: item, to: &part)
            }
            if part.photoURLs.isEmpty && part.videoURLs.isEmpty {
                // Some items share only a preview, with no typed artwork or asset.
                if part.moments.isEmpty {
                    part.moments.append(.init(
                        value: JournalMoment(kind: .other, title: suggestion.title, date: part.date, sharedItemID: item.id),
                        artworkURL: nil
                    ))
                }
                if part.moments.allSatisfy({ $0.artworkURL == nil }),
                   let image = try await shared(UIImage.self, from: item),
                   let preview = await image.byPreparingThumbnail(ofSize: CGSize(width: 512, height: 512)) {
                    part.moments[0].value.artworkData = preview.jpegData(compressionQuality: 0.88)
                }
            }
            content.photoURLs += part.photoURLs
            content.videoURLs += part.videoURLs
            content.moments += part.moments
        }
        if content.moments.isEmpty {
            content.moments.append(.init(
                value: JournalMoment(kind: .other, title: suggestion.title, date: suggestion.date?.start),
                artworkURL: nil
            ))
        }
        return try await importer.importContent(content, maximumImageCount: maximumImageCount)
    }

    private func shared<Asset: JournalingSuggestionAsset>(
        _ type: Asset.Type, from item: JournalingSuggestion.ItemContent
    ) async throws -> Asset? {
        guard item.hasContent(ofType: type) else { return nil }
        do {
            return try await item.content(forType: type)
        } catch {
            try Task.checkCancellation()
            if error is CancellationError { throw error }
            return nil
        }
    }

    private func appendPhotos(
        from item: JournalingSuggestion.ItemContent,
        to content: inout JournalSuggestionContent
    ) async throws {
        if let live = try await shared(JournalingSuggestion.LivePhoto.self, from: item) {
            content.photoURLs.append(live.image)
            content.videoURLs.append(live.video)
        } else {
            if let photo = try await shared(JournalingSuggestion.Photo.self, from: item) {
                content.photoURLs.append(photo.photo)
            }
            if let video = try await shared(JournalingSuggestion.Video.self, from: item) {
                content.videoURLs.append(video.url)
            }
        }
    }

    private func appendLocations(
        from item: JournalingSuggestion.ItemContent,
        to content: inout JournalSuggestionContent
    ) async throws {
        try Task.checkCancellation()
        var locations = try await shared(JournalingSuggestion.LocationGroup.self, from: item)?.locations ?? []
        if let individual = try await shared(JournalingSuggestion.Location.self, from: item) {
            locations.append(individual)
        }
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
        from item: JournalingSuggestion.ItemContent,
        to content: inout JournalSuggestionContent
    ) async throws {
        try Task.checkCancellation()
        var workouts = try await shared(JournalingSuggestion.WorkoutGroup.self, from: item)?.workouts ?? []
        if let individual = try await shared(JournalingSuggestion.Workout.self, from: item) {
            workouts.append(individual)
        }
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
        if let activity = try await shared(JournalingSuggestion.MotionActivity.self, from: item) {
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
        from item: JournalingSuggestion.ItemContent,
        to content: inout JournalSuggestionContent
    ) async throws {
        try Task.checkCancellation()
        if let song = try await shared(JournalingSuggestion.Song.self, from: item) {
            content.moments.append(.init(
                value: JournalMoment(
                    kind: .song,
                    title: Self.nonEmpty(song.song) ?? String(localized: "Musique"),
                    subtitle: Self.joined(song.artist, song.album),
                    date: song.date,
                    songArtist: Self.nonEmpty(song.artist),
                    songAlbum: Self.nonEmpty(song.album)
                ),
                artworkURL: song.artwork
            ))
        }
        if let podcast = try await shared(JournalingSuggestion.Podcast.self, from: item) {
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
            if let item = try await shared(JournalingSuggestion.GenericMedia.self, from: item) {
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
        from item: JournalingSuggestion.ItemContent,
        to content: inout JournalSuggestionContent
    ) async throws {
        try Task.checkCancellation()
        if let contact = try await shared(JournalingSuggestion.Contact.self, from: item) {
            content.moments.append(.init(
                value: JournalMoment(kind: .contact, title: contact.name),
                artworkURL: contact.photo
            ))
        }
        if #available(iOS 18.0, *) {
            if let reflection = try await shared(JournalingSuggestion.Reflection.self, from: item) {
                content.moments.append(.init(
                    value: JournalMoment(
                        kind: .reflection,
                        title: String(localized: "Réflexion"),
                        reflectionPrompt: reflection.prompt
                    ),
                    artworkURL: nil
                ))
            }
            if let item = try await shared(JournalingSuggestion.StateOfMind.self, from: item) {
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
        from item: JournalingSuggestion.ItemContent,
        to content: inout JournalSuggestionContent
    ) async throws {
        try Task.checkCancellation()
        if let event = try await shared(JournalingSuggestion.EventPoster.self, from: item) {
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
