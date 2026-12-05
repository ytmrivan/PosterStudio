import Foundation

enum WallpaperKind: String, Codable {
    case image, video, tendies, other
}

struct WallpaperItem: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var filename: String
    var kind: WallpaperKind
    var dateAdded: Date

    init(name: String, filename: String, kind: WallpaperKind) {
        self.id = UUID()
        self.name = name
        self.filename = filename
        self.kind = kind
        self.dateAdded = .now
    }
}