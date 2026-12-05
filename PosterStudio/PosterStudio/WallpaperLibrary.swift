import Foundation
import SwiftUI
import UniformTypeIdentifiers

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
        for source in urls {
            let hasAccess = source.startAccessingSecurityScopedResource()
            defer {
                if hasAccess { source.stopAccessingSecurityScopedResource() }
            }

            do {
                let ext = source.pathExtension.isEmpty ? "file" : source.pathExtension.lowercased()
                let destinationName = "\(UUID().uuidString).\(ext)"
                let destination = filesURL.appendingPathComponent(destinationName)
                try FileManager.default.copyItem(at: source, to: destination)

                let kind: WallpaperKind
                switch ext {
                case "jpg", "jpeg", "png", "heic", "webp":
                    kind = .image
                case "mov", "mp4", "m4v":
                    kind = .video
                case "tendies":
                    kind = .tendies
                default:
                    kind = .other
                }

                let item = WallpaperItem(
                    name: source.deletingPathExtension().lastPathComponent,
                    filename: destinationName,
                    kind: kind
                )
                items.insert(item, at: 0)
            } catch {
                importError = "Не удалось импортировать \(source.lastPathComponent): \(error.localizedDescription)"
            }
        }
        save()
    }

    func delete(_ item: WallpaperItem) {
        try? FileManager.default.removeItem(at: fileURL(for: item))
        items.removeAll { $0.id == item.id }
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: metadataURL),
              let decoded = try? JSONDecoder().decode([WallpaperItem].self, from: data) else { return }
        items = decoded.filter { FileManager.default.fileExists(atPath: fileURL(for: $0).path) }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        try? data.write(to: metadataURL, options: .atomic)
    }
}