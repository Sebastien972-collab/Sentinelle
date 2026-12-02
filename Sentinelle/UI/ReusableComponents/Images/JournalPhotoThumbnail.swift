import SwiftUI

/// Decodes a display-sized image off the main actor, never the full original.
struct JournalPhotoThumbnail: View {
    let id: UUID
    let data: Data
    var contentMode: ContentMode = .fill
    @Environment(\.displayScale) private var displayScale
    @State private var image: UIImage?
    @State private var failed = false

    var body: some View {
        GeometryReader { geometry in
            let pixels = min(2_048, max(64, Int(max(geometry.size.width, geometry.size.height) * displayScale)))
            ZStack {
                Color.secondary.opacity(0.08)
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                } else if failed {
                    Image(systemName: "photo.badge.exclamationmark")
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Photo indisponible")
                } else {
                    ProgressView()
                }
            }
            .task(id: "\(id)-\(pixels)") {
                let key = "\(id)-\(pixels)" as NSString
                if let cached = JournalThumbnailCache.images.object(forKey: key) {
                    image = cached
                    return
                }
                do {
                    let thumbnail = try await JournalPhotoProcessor.thumbnail(data: data, maximumPixelSize: pixels)
                    try Task.checkCancellation()
                    guard let decoded = UIImage(data: thumbnail),
                          let prepared = await decoded.byPreparingForDisplay() else {
                        failed = true
                        return
                    }
                    try Task.checkCancellation()
                    JournalThumbnailCache.images.setObject(prepared, forKey: key, cost: pixels * pixels * 4)
                    image = prepared
                    failed = false
                } catch is CancellationError {
                    // Leaving a carousel page cancels its thumbnail work.
                } catch {
                    if !Task.isCancelled { failed = true }
                }
            }
        }
    }
}

@MainActor
private enum JournalThumbnailCache {
    static let images: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.totalCostLimit = 24 * 1_024 * 1_024
        cache.countLimit = 40
        return cache
    }()
}
