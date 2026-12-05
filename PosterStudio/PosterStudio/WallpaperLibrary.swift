import Foundation
import SwiftUI

@MainActor
final class WallpaperLibrary: ObservableObject {
    @Published private(set) var items: [WallpaperItem] = []
    @Published var importError: String?

    private let metadataURL: URL
    private let filesURL: URL

    init() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        filesURL = documents.appendingPathComponent("PosterStudioImports", isDirectory: true)
        metadataURL = documents.appendingPathComponent("poster-studio-library.json")
        try? FileManager.default.createDirectory(at: filesURL, withIntermediateDirectories: true)
        load()
    }

    func fileURL(for item: WallpaperItem) -> URL {
        filesURL.appendingPathComponent(item.filename)
    }

    func importFiles(_ urls: [URL]) {
        var failures: [String] = []
        for source in urls {
            let hasAccess = source.startAccessingSecurityScopedResource()
            defer { if hasAccess { source.stopAccessingSecurityScopedResource() } }

            do {
                let ext = source.pathExtension.lowercased()
                let kind = Self.kind(for: ext)
                guard kind != .other || ext == "tendies" else {
                    throw ImportFailure.unsupportedType
                }
                let safeExtension = ext.isEmpty ? "file" : ext
                let destinationName = "\(UUID().uuidString).\(safeExtension)"
                let destination = filesURL.appendingPathComponent(destinationName)
                try FileManager.default.copyItem(at: source, to: destination)
                let item = WallpaperItem(
                    name: source.deletingPathExtension().lastPathComponent,
                    filename: destinationName,
                    kind: kind
                )
                items.insert(item, at: 0)
            } catch {
                failures.append("\(source.lastPathComponent): \(error.localizedDescription)")
            }
        }
        save()
        if !failures.isEmpty {
            importError = failures.joined(separator: "\n")
        }
    }

    func toggleFavorite(_ item: WallpaperItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].isFavorite.toggle()
        save()
    }

    func rename(_ item: WallpaperItem, to newName: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index].name = trimmed
        save()
    }

    func delete(_ item: WallpaperItem) {
        try? FileManager.default.removeItem(at: fileURL(for: item))
        items.removeAll { $0.id == item.id }
        save()
    }

    private static func kind(for ext: String) -> WallpaperKind {
        switch ext {
        case "jpg", "jpeg", "png", "heic", "heif", "webp", "gif", "tif", "tiff", "bmp":
            return .image
        case "mov", "mp4", "m4v":
            return .video
        case "tendies":
            return .tendies
        default:
            return .other
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: metadataURL),
              let decoded = try? JSONDecoder().decode([WallpaperItem].self, from: data) else { return }
        items = decoded.filter { FileManager.default.fileExists(atPath: fileURL(for: $0).path) }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(items)
            try data.write(to: metadataURL, options: .atomic)
        } catch {
            importError = "Не удалось сохранить медиатеку: \(error.localizedDescription)"
        }
    }
}

private enum ImportFailure: LocalizedError {
    case unsupportedType
    var errorDescription: String? {
        "Этот формат пока не поддерживается. Можно импортировать изображения, видео и .tendies."
    }
}