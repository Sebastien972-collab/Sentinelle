import SwiftUI
import CoreTransferable
import UniformTypeIdentifiers

struct JournalPhotoViewer: View {
    let photos: [JournalPhoto]
    @State private var selectedID: UUID
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(photos: [JournalPhoto], selectedID: UUID) {
        self.photos = photos
        _selectedID = State(initialValue: selectedID)
    }

    private var currentIndex: Int { photos.firstIndex(where: { $0.id == selectedID }) ?? 0 }

    var body: some View {
        NavigationStack {
            TabView(selection: $selectedID) {
                ForEach(Array(photos.enumerated()), id: \.element.id) { index, photo in
                    Group {
                        if let data = photo.data, abs(index - currentIndex) <= 1 {
                            ZoomableScrollView {
                                JournalPhotoThumbnail(id: photo.id, data: data, contentMode: .fit)
                            }
                            .accessibilityLabel("Photo \(index + 1) sur \(photos.count)")
                        } else {
                            Color.black
                        }
                    }
                    .tag(photo.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .background(.black)
            .safeAreaInset(edge: .bottom, spacing: 0) { thumbnails }
            .navigationTitle(Text("Photo \(currentIndex + 1) sur \(photos.count)"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer", systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly)
                        .frame(minWidth: 44, minHeight: 44)
                }
                ToolbarItem(placement: .primaryAction) {
                    if let data = photos.first(where: { $0.id == selectedID })?.data {
                        ShareLink(item: JournalPhotoExport(data: data), preview: SharePreview("Photo du journal")) {
                            Image(systemName: "square.and.arrow.up").frame(minWidth: 44, minHeight: 44)
                        }
                        .accessibilityLabel("Partager la photo")
                    }
                }
            }
            .onAppear {
                if !photos.contains(where: { $0.id == selectedID }), let first = photos.first {
                    selectedID = first.id
                }
            }
        }
    }

    private var thumbnails: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 8) {
                    ForEach(Array(photos.enumerated()), id: \.element.id) { index, photo in
                        if let data = photo.data {
                            Button {
                                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { selectedID = photo.id }
                            } label: {
                                JournalPhotoThumbnail(id: photo.id, data: data)
                                    .frame(width: 52, height: 52)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(photo.id == selectedID ? Color.accentColor : .clear, lineWidth: 3)
                                    }
                                    .padding(3)
                            }
                            .buttonStyle(.plain)
                            .id(photo.id)
                            .accessibilityLabel("Afficher la photo \(index + 1)")
                            .accessibilityAddTraits(photo.id == selectedID ? .isSelected : [])
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
            }
            .background(.regularMaterial)
            .onChange(of: selectedID, initial: true) { _, id in
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { proxy.scrollTo(id, anchor: .center) }
            }
        }
        .frame(height: 78)
    }
}

/// Advertise a JPEG to sharing destinations, including for legacy HEIC/PNG
/// attachments. Conversion occurs only when the user explicitly shares.
private struct JournalPhotoExport: Transferable, Sendable {
    let data: Data

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .jpeg) { photo in
            try await JournalPhotoProcessor.process(data: photo.data)
        }
    }
}
