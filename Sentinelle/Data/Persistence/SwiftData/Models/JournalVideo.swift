import Foundation
import SwiftData

@Model
final class JournalVideo {
    var id: UUID = UUID()
    var fileExtension: String = "mov"
    var byteCount: Int = 0
    var fingerprint: Data = Data()
    @Attribute(.externalStorage) var data: Data = Data()
    @Attribute(.externalStorage) var posterData: Data = Data()
    var journal: Journal?

    init(id: UUID, imported: JournalVideoImport) {
        self.id = id
        fileExtension = imported.fileExtension
        byteCount = imported.data.count
        fingerprint = imported.fingerprint
        data = imported.data
        posterData = imported.posterData
    }
}
