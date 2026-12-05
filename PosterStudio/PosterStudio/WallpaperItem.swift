import Foundation

enum WallpaperKind: String, Codable, CaseIterable {
    case image, video, tendies, other

    var title: String {
        switch self {
        case .image: return "Изображение"
        case .video: return "Видео"
        case .tendies: return "Tendies"
        case .other: return "Файл"
        }
    }

    var symbol: String {
        switch self {
        case .image: return "photo"
        case .video: return "play.rectangle"
        case .tendies: return "shippingbox"
        case .other: return "doc"
        }
    }
}

struct WallpaperItem: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    var filename: String
    var kind: WallpaperKind
    var dateAdded: Date
    var isFavorite: Bool

    init(name: String, filename: String, kind: WallpaperKind) {
        id = UUID()
        self.name = name
        self.filename = filename
        self.kind = kind
        dateAdded = .now
        isFavorite = false
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, filename, kind, dateAdded, isFavorite
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(UUID.self, forKey: .id)
        name = try values.decode(String.self, forKey: .name)
        filename = try values.decode(String.self, forKey: .filename)
        kind = try values.decode(WallpaperKind.self, forKey: .kind)
        dateAdded = try values.decode(Date.self, forKey: .dateAdded)
        isFavorite = try values.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
    }
}