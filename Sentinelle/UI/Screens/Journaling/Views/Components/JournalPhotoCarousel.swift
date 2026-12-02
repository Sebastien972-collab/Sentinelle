import SwiftUI

/// Shared by the editor and saved entries; editing controls are opt-in.
struct JournalPhotoCarousel: View {
    let photos: [JournalPhoto]
    var onAdd: (() -> Void)?
    var onRemove: ((UUID) -> Void)?
    var onMove: ((UUID, Int) -> Void)?
    var onRetry: ((UUID) -> Void)?
    @ScaledMetric(relativeTo: .footnote) private var cardHeight: CGFloat = 230
    @State private var visibleID: UUID?
    @State private var preview: PreviewSelection?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct PreviewSelection: Identifiable { let id: UUID }
    private var visibleIndex: Int { photos.firstIndex(where: { $0.id == visibleID }) ?? 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if photos.isEmpty {
                if let onAdd {
                    Button(action: onAdd) {
                        Label("Ajouter des photos", systemImage: "photo.badge.plus")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.bordered)
                }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 12) {
                        ForEach(Array(photos.enumerated()), id: \.element.id) { index, photo in
                            photoCard(photo, index: index)
                                .containerRelativeFrame(.horizontal) { width, _ in
                                    max(1, width - (photos.count > 1 ? 36 : 0))
                                }
                                .id(photo.id)
                        }
                    }
                    .scrollTargetLayout()
                }
                .frame(height: cardHeight)
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $visibleID)
                HStack {
                    Text("Photo \(visibleIndex + 1) sur \(photos.count)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 8)
                    if let onAdd {
                        Button(action: onAdd) {
                            Label("Ajouter", systemImage: "plus")
                                .font(.subheadline)
                                .frame(minHeight: 44)
                        }
                        .accessibilityLabel("Ajouter des photos")
                    }
                }
                if photos.indices.contains(visibleIndex), case .failed(let message) = photos[visibleIndex].state {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .onChange(of: photos.map(\.id), initial: true) { _, ids in
            if let visibleID, ids.contains(visibleID) { return }
            visibleID = ids.first
        }
        .fullScreenCover(item: $preview) { selection in
            JournalPhotoViewer(photos: photos.filter { $0.data != nil }, selectedID: selection.id)
        }
    }

    @ViewBuilder
    private func photoCard(_ photo: JournalPhoto, index: Int) -> some View {
        ZStack(alignment: .topTrailing) {
            if let data = photo.data {
                Button {
                    preview = PreviewSelection(id: photo.id)
                } label: {
                    JournalPhotoThumbnail(id: photo.id, data: data)
                        .frame(height: cardHeight)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Ouvrir la photo \(index + 1) sur \(photos.count)")
                .accessibilityHint("Affiche la photo en plein écran.")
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
                        Button("Retirer la photo", systemImage: "trash", role: .destructive) { onRemove(photo.id) }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.body.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .background(.regularMaterial, in: Circle())
                }
                .padding(8)
                .accessibilityLabel("Options de la photo \(index + 1)")
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: photo.state)
    }

    @ViewBuilder
    private func importPlaceholder(_ photo: JournalPhoto) -> some View {
        VStack(spacing: 12) {
            switch photo.state {
            case .failed:
                Image(systemName: "icloud.slash").font(.title2)
                Text("Photo non importée").font(.footnote).multilineTextAlignment(.center)
                if let onRetry {
                    Button("Réessayer") { onRetry(photo.id) }.frame(minHeight: 44)
                }
            case .waiting, .loading, .ready:
                ProgressView()
                Text("Chargement de la photo…").font(.footnote)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 44)
        .padding(.bottom, 12)
    }
}
