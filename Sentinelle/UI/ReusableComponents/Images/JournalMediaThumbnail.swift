import SwiftUI

struct JournalMediaThumbnail: View {
    let photo: JournalPhoto

    var body: some View {
        ZStack {
            if let data = photo.data {
                JournalPhotoThumbnail(id: photo.id, data: data)
            } else {
                Color.secondary.opacity(0.12)
            }
            if photo.isVideo {
                Image(systemName: "play.circle.fill")
                    .font(.title)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.white, .black.opacity(0.65))
                    .accessibilityHidden(true)
            }
        }
    }
}
