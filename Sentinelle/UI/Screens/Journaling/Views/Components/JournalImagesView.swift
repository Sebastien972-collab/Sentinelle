import SwiftUI

struct JournalImagesView: View {
    let journal: Journal
    @State private var photos: [JournalPhoto]

    init(journal: Journal) {
        self.journal = journal
        _photos = State(initialValue: journal.imageData.map { JournalPhoto(data: $0) })
    }

    var body: some View {
        JournalPhotoCarousel(photos: photos)
            .onChange(of: journal.imageData) { _, data in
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
