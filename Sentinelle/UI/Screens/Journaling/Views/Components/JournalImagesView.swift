import SwiftUI

struct JournalImagesView: View {
    let journal: Journal
    @State private var photos: [JournalPhoto] = []

    var body: some View {
        Group {
            if !photos.isEmpty {
                JournalPhotoCarousel(photos: photos)
            }
        }
        .onChange(of: journal.imageData, initial: true) { _, data in
            // Reuse identities when the author reorders the saved attachments.
            var previous = photos
            photos = data.map { bytes in
                if let index = previous.firstIndex(where: { $0.data == bytes }) {
                    return previous.remove(at: index)
                }
                return JournalPhoto(data: bytes)
            }
        }
    }
}
