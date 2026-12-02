import SwiftUI

/// Shared by the editor and saved entries; editing controls are opt-in.
struct JournalPhotoCarousel: View {
    let photos: [JournalPhoto]
    let moments: [JournalMoment]
    var onRemove: ((UUID) -> Void)?
    var onMove: ((UUID, Int) -> Void)?
    var onRetry: ((UUID) -> Void)?
    @ScaledMetric(relativeTo: .footnote) private var cardHeight: CGFloat = 230
    @State private var visibleID: PageID?
    @State private var presentedMoment: JournalMoment?
    @State private var preview: PreviewSelection?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct PreviewSelection: Identifiable { let id: UUID }
    private enum PageID: Hashable {
        case media(UUID)
        case moment(UUID)
    }

    var body: some View {
        let pages = photos.map { PageID.media($0.id) } + moments.map { PageID.moment($0.id) }
        let visibleIndex = visibleID.flatMap { pages.firstIndex(of: $0) } ?? 0

        VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 12) {
                    ForEach(Array(photos.enumerated()), id: \.element.id) { index, photo in
                        photoCard(photo, index: index)
                            .modifier(PageWidth(count: pages.count))
                            .id(PageID.media(photo.id))
                    }
                    ForEach(moments) { moment in
                        momentCard(moment)
                            .modifier(PageWidth(count: pages.count))
                            .id(PageID.moment(moment.id))
                    }
                }
                .scrollTargetLayout()
            }
            .frame(height: cardHeight)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $visibleID)
            Text("Élément \(visibleIndex + 1) sur \(pages.count)")
                .font(.caption)
                .foregroundStyle(.secondary)
            if photos.indices.contains(visibleIndex), case .failed(let message) = photos[visibleIndex].state {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onChange(of: pages, initial: true) { previous, current in
            if onRemove != nil, !previous.isEmpty,
               let added = current.first(where: { !previous.contains($0) }) {
                visibleID = added
            } else if visibleID.map(current.contains) != true {
                visibleID = current.first
            }
        }
        .sheet(item: $presentedMoment) { moment in
            ScrollView { JournalMomentsView(moments: [moment]).padding() }
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .fullScreenCover(item: $preview) { selection in
            JournalPhotoViewer(photos: photos.filter { $0.state == .ready }, selectedID: selection.id)
        }
    }

    @ViewBuilder
    private func photoCard(_ photo: JournalPhoto, index: Int) -> some View {
        ZStack(alignment: .topTrailing) {
            if photo.state == .ready {
                Button {
                    preview = PreviewSelection(id: photo.id)
                } label: {
                    JournalMediaThumbnail(photo: photo)
                        .frame(height: cardHeight)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(photo.isVideo ? Text("Lire la vidéo \(index + 1)") : Text("Ouvrir la photo \(index + 1)"))
            } else {
                importPlaceholder(photo)
                    .frame(maxWidth: .infinity)
                    .frame(height: cardHeight)
                    .background(.quaternary)
            }
            if onRemove != nil || onMove != nil {
                Menu {
                    if let onMove {
                        Button("Déplacer avant", systemImage: "arrow.left") { onMove(photo.id, -1) }
                            .disabled(index == 0)
                        Button("Déplacer après", systemImage: "arrow.right") { onMove(photo.id, 1) }
                            .disabled(index == photos.count - 1)
                    }
                    if case .failed = photo.state, let onRetry {
                        Button("Réessayer", systemImage: "arrow.clockwise") { onRetry(photo.id) }
                    }
                    if let onRemove {
                        Button("Retirer le média", systemImage: "trash", role: .destructive) { onRemove(photo.id) }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.body.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .background(.regularMaterial, in: Circle())
                }
                .padding(8)
                .accessibilityLabel("Options du média \(index + 1)")
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: photo.state)
    }

    @ViewBuilder
    private func momentCard(_ moment: JournalMoment) -> some View {
        if moment.kind == .song {
            JournalSongButton(moment: moment) { momentLabel(moment) }
        } else {
            Button { presentedMoment = moment } label: { momentLabel(moment) }
                .buttonStyle(.plain)
        }
    }

    private func momentLabel(_ moment: JournalMoment) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let artwork = moment.artworkData {
                JournalPhotoThumbnail(id: moment.id, data: artwork, contentMode: .fit)
            } else {
                Image(systemName: moment.kind.symbolName)
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityHidden(true)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(moment.title)
                    .font(.headline)
                    .lineLimit(2)
                if let detail = moment.subtitle ?? moment.reflectionPrompt {
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                } else if let date = moment.date {
                    Text(date, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.leading, 14)
            .padding(.trailing, moment.kind == .song ? 56 : 14)
            .padding(.bottom, 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: cardHeight)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func importPlaceholder(_ photo: JournalPhoto) -> some View {
        VStack(spacing: 12) {
            switch photo.state {
            case .failed:
                Image(systemName: "icloud.slash").font(.title2)
                Text("Média non importé").font(.footnote).multilineTextAlignment(.center)
                if let onRetry {
                    Button("Réessayer") { onRetry(photo.id) }.frame(minHeight: 44)
                }
            case .waiting, .loading, .ready:
                ProgressView()
                Text("Chargement du média…").font(.footnote)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 44)
        .padding(.bottom, 12)
    }
}

private struct PageWidth: ViewModifier {
    let count: Int

    func body(content: Content) -> some View {
        content.containerRelativeFrame(.horizontal) { width, _ in
            max(1, width - (count > 1 ? 36 : 0))
        }
    }
}
