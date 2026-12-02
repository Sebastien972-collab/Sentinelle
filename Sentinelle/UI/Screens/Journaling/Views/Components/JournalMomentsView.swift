import MapKit
import SwiftUI

/// Shared by the editor and read-only entry screens; removing a card only edits the draft.
struct JournalMomentsView: View {
    let moments: [JournalMoment]
    var onRemove: ((UUID) -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(moments) { moment in
                JournalMomentCard(moment: moment, onRemove: onRemove)
            }
        }
    }
}

private struct JournalMomentCard: View {
    let moment: JournalMoment
    let onRemove: ((UUID) -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                if moment.kind == .song {
                    JournalSongButton(moment: moment) {
                        header.padding(.trailing, 44)
                    }
                } else {
                    header
                }

                if let onRemove {
                    Button(role: .destructive) { onRemove(moment.id) } label: {
                        Image(systemName: "xmark")
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.borderless)
                    .accessibilityLabel("Retirer ce moment")
                }
            }

            if let prompt = moment.reflectionPrompt {
                Text(prompt)
                    .font(.body)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }

            if let state = moment.stateOfMind {
                VStack(alignment: .leading, spacing: 6) {
                    Text(JournalMomentPresentation.stateTitle(state))
                        .font(.subheadline.weight(.medium))
                    if let kind = JournalMomentPresentation.stateKind(state) {
                        Text(kind)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    if let labels = JournalMomentPresentation.stateLabels(state) {
                        Text(labels)
                            .font(.subheadline)
                    }
                    if let associations = JournalMomentPresentation.stateAssociations(state) {
                        Text(associations)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }

            if let metrics = moment.metrics {
                ForEach(JournalMomentPresentation.metrics(metrics)) { metric in
                    LabeledContent(metric.title, value: metric.value)
                        .font(.subheadline)
                }
            }

            if moment.kind == .event, let endDate = moment.endDate {
                LabeledContent("Fin", value: endDate.formatted(date: .abbreviated, time: .shortened))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if moment.isEventHost == true {
                Label("Vous organisez cet événement", systemImage: "person.crop.circle.badge.checkmark")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if let coordinate = moment.coordinate, coordinate.isValid {
                locationMap(coordinate)
            } else if routeCoordinates.count > 1 {
                Map(initialPosition: .automatic, interactionModes: []) {
                    MapPolyline(coordinates: routeCoordinates)
                        .stroke(.tint, lineWidth: 3)
                }
                .mapControlVisibility(.hidden)
                .frame(height: 140)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityLabel("Parcours de l’activité partagée")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            if let artwork = moment.artworkData {
                JournalPhotoThumbnail(id: moment.id, data: artwork)
                    .frame(width: 56, height: 56)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .accessibilityHidden(true)
            } else {
                Image(systemName: moment.kind.symbolName)
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .frame(width: 28)
                    .accessibilityHidden(true)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(moment.title)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                if let subtitle = moment.subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let date = moment.date {
                    Text(date, format: .dateTime.day().month().year().hour().minute())
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
        }
    }

    private var routeCoordinates: [CLLocationCoordinate2D] {
        (moment.route ?? []).filter(\.isValid).map {
            CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude)
        }
    }

    private func locationMap(_ coordinate: JournalMoment.Coordinate) -> some View {
        let location = CLLocationCoordinate2D(latitude: coordinate.latitude, longitude: coordinate.longitude)
        return Map(initialPosition: .region(MKCoordinateRegion(
            center: location,
            span: MKCoordinateSpan(latitudeDelta: 0.015, longitudeDelta: 0.015)
        )), interactionModes: []) {
            Marker(moment.title, coordinate: location)
        }
        .mapControlVisibility(.hidden)
        .frame(height: 140)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityLabel("Aperçu du lieu partagé")
    }
}

extension JournalMoment.Kind {
    var symbolName: String {
        switch self {
        case .reflection: "text.bubble"
        case .location: "mappin.and.ellipse"
        case .workout: "figure.run"
        case .song: "music.note"
        case .podcast: "mic"
        case .contact: "person.crop.circle"
        case .stateOfMind: "heart.text.clipboard"
        case .motion: "figure.walk"
        case .event: "calendar"
        case .media: "play.circle"
        case .other: "sparkles"
        }
    }
}
