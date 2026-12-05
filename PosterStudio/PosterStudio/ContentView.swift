import SwiftUI
import UniformTypeIdentifiers
import AVKit
import UIKit
import ImageIO

private enum LibraryFilter: String, CaseIterable {
    case all = "Все"
    case images = "Фото"
    case videos = "Видео"
    case tendies = "Tendies"
    case favorites = "Избранное"

    func includes(_ item: WallpaperItem) -> Bool {
        switch self {
        case .all: return true
        case .images: return item.kind == .image
        case .videos: return item.kind == .video
        case .tendies: return item.kind == .tendies
        case .favorites: return item.isFavorite
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var library: WallpaperLibrary
    @State private var showingImporter = false
    @State private var selectedItem: WallpaperItem?
    @State private var searchText = ""
    @State private var filter: LibraryFilter = .all

    private var visibleItems: [WallpaperItem] {
        library.items.filter {
            filter.includes($0) &&
            (searchText.isEmpty || $0.name.localizedCaseInsensitiveContains(searchText))
        }
    }

    var body: some View {
        TabView {
            libraryScreen
                .tabItem { Label("Медиатека", systemImage: "square.grid.2x2") }
            importScreen
                .tabItem { Label("Импорт", systemImage: "plus.circle") }
            aboutScreen
                .tabItem { Label("О проекте", systemImage: "info.circle") }
        }
        .tint(.cyan)
        .sheet(item: $selectedItem) { item in
            WallpaperDetailView(item: item)
                .environmentObject(library)
        }
        .alert("Ошибка", isPresented: Binding(
            get: { library.importError != nil },
            set: { if !$0 { library.importError = nil } }
        )) {
            Button("OK", role: .cancel) { library.importError = nil }
        } message: {
            Text(library.importError ?? "")
        }
    }

    private var libraryScreen: some View {
        NavigationStack {
            Group {
                if library.items.isEmpty {
                    ContentUnavailableView {
                        Label("Медиатека пуста", systemImage: "photo.on.rectangle.angled")
                    } description: {
                        Text("Добавь изображения, видео или .tendies — они останутся на этом iPhone.")
                    } actions: {
                        Button("Импортировать") { showingImporter = true }
                            .buttonStyle(.borderedProminent)
                            .tint(.cyan)
                    }
                } else {
                    VStack(spacing: 12) {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(LibraryFilter.allCases, id: \.self) { option in
                                    Button {
                                        filter = option
                                    } label: {
                                        Text(option.rawValue)
                                            .font(.subheadline.weight(.medium))
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 8)
                                            .background(filter == option ? Color.cyan : Color.white.opacity(0.08))
                                            .foregroundStyle(filter == option ? Color.black : Color.primary)
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                        }

                        if visibleItems.isEmpty {
                            ContentUnavailableView.search(text: searchText.isEmpty ? filter.rawValue : searchText)
                        } else {
                            ScrollView {
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                                    ForEach(visibleItems) { item in
                                        Button {
                                            selectedItem = item
                                        } label: {
                                            WallpaperTile(item: item, url: library.fileURL(for: item))
                                        }
                                        .buttonStyle(.plain)
                                        .contextMenu {
                                            Button {
                                                library.toggleFavorite(item)
                                            } label: {
                                                Label(item.isFavorite ? "Убрать из избранного" : "В избранное",
                                                      systemImage: item.isFavorite ? "star.slash" : "star")
                                            }
                                            ShareLink(item: library.fileURL(for: item)) {
                                                Label("Поделиться файлом", systemImage: "square.and.arrow.up")
                                            }
                                            Button(role: .destructive) {
                                                library.delete(item)
                                            } label: {
                                                Label("Удалить", systemImage: "trash")
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.bottom, 20)
                            }
                        }
                    }
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Poster Studio")
            .searchable(text: $searchText, prompt: "Поиск в медиатеке")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingImporter = true } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Импортировать файлы")
                }
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.image, .movie, .data],
                allowsMultipleSelection: true
            ) { handleImport($0) }
        }
    }

    private var importScreen: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Spacer()
                Image(systemName: "square.and.arrow.down.on.square")
                    .font(.system(size: 54, weight: .light))
                    .foregroundStyle(.cyan)
                Text("Твоя коллекция обоев")
                    .font(.title2.bold())
                Text("Выбери изображения, видео или файлы .tendies в приложении «Файлы». Импортированные материалы хранятся локально.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 28)
                Button { showingImporter = true } label: {
                    Label("Выбрать файлы", systemImage: "folder")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.cyan)
                .padding(.horizontal, 32)
                Text("Формат .tendies пока сохраняется как оригинальный файл. Для разбора нужен пример файла или спецификация.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)
                Spacer()
            }
            .navigationTitle("Импорт")
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.image, .movie, .data],
                allowsMultipleSelection: true
            ) { handleImport($0) }
        }
    }

    private var aboutScreen: some View {
        NavigationStack {
            List {
                Section("Приложение") {
                    LabeledContent("Версия", value: "0.2.0")
                    LabeledContent("Платформа", value: "iPhone / iOS 17+")
                    LabeledContent("Хранение", value: "Только на устройстве")
                }
                Section("Возможности") {
                    Label("Импорт фото и видео", systemImage: "checkmark.circle.fill")
                    Label("Поиск и фильтры", systemImage: "checkmark.circle.fill")
                    Label("Избранное", systemImage: "checkmark.circle.fill")
                    Label("Переименование и удаление", systemImage: "checkmark.circle.fill")
                    Label("Предпросмотр и экспорт файлов", systemImage: "checkmark.circle.fill")
                }
                Section("Ограничения iOS") {
                    Text("Приложение может хранить и показывать видео, но не может через публичный API автоматически назначить произвольное видео системными обоями.")
                    Text(".tendies распознаётся по расширению. Внутренняя структура пока неизвестна, поэтому файл не распаковывается и не применяется.")
                }
            }
            .navigationTitle("О проекте")
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls): library.importFiles(urls)
        case .failure(let error): library.importError = error.localizedDescription
        }
    }
}

private struct WallpaperTile: View {
    let item: WallpaperItem
    let url: URL

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 17)
                    .fill(Color.white.opacity(0.07))
                    .overlay {
                        if item.kind == .image {
                            ImageThumbnail(url: url)
                                .clipShape(RoundedRectangle(cornerRadius: 17))
                        } else {
                            VStack(spacing: 9) {
                                Image(systemName: item.kind.symbol)
                                    .font(.system(size: 35))
                                    .foregroundStyle(.cyan)
                                Text(item.kind.title.uppercased())
                                    .font(.caption2.bold())
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .frame(height: 185)
                    .clipped()
                if item.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.yellow)
                        .padding(9)
                        .background(.black.opacity(0.55), in: Circle())
                        .padding(9)
                }
                if item.kind == .video {
                    Image(systemName: "play.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                        .padding(8)
                        .background(.black.opacity(0.55), in: Circle())
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                }
            }
            Text(item.name)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
            Text(item.kind.title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
    }
}

private struct ImageThumbnail: View {
    let url: URL

    var body: some View {
        Group {
            if let image = Self.thumbnail(at: url) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 185)
        .clipped()
    }

    private static func thumbnail(at url: URL) -> UIImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateThumbnailAtIndex(
                source, 0,
                [kCGImageSourceCreateThumbnailFromImageAlways: true,
                 kCGImageSourceThumbnailMaxPixelSize: 700] as CFDictionary
              ) else { return nil }
        return UIImage(cgImage: image)
    }
}

private struct WallpaperDetailView: View {
    @EnvironmentObject private var library: WallpaperLibrary
    @Environment(\.dismiss) private var dismiss
    @State private var itemName: String
    @State private var showingRename = false
    let item: WallpaperItem

    init(item: WallpaperItem) {
        self.item = item
        _itemName = State(initialValue: item.name)
    }

    private var currentItem: WallpaperItem {
        library.items.first(where: { $0.id == item.id }) ?? item
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Group {
                    if item.kind == .image {
                        ImageDetailPreview(url: library.fileURL(for: item))
                            .frame(maxHeight: 470)
                    } else if item.kind == .video {
                        VideoPlayer(player: AVPlayer(url: library.fileURL(for: item)))
                            .frame(maxHeight: 430)
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                    } else {
                        VStack(spacing: 14) {
                            Image(systemName: item.kind.symbol)
                                .font(.system(size: 64))
                                .foregroundStyle(.cyan)
                            Text(item.kind == .tendies
                                 ? "Файл .tendies сохранён без изменений. Разбор формата пока не реализован."
                                 : "Предпросмотр этого типа файла недоступен.")
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 240)
                    }
                }

                VStack(spacing: 6) {
                    Text(currentItem.name).font(.headline)
                    Text("\(currentItem.kind.title) · добавлено \(currentItem.dateAdded.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 12) {
                    Button {
                        library.toggleFavorite(currentItem)
                    } label: {
                        Label(currentItem.isFavorite ? "В избранном" : "В избранное",
                              systemImage: currentItem.isFavorite ? "star.fill" : "star")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    ShareLink(item: library.fileURL(for: currentItem)) {
                        Label("Поделиться", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                Button("Переименовать") {
                    itemName = currentItem.name
                    showingRename = true
                }
                .buttonStyle(.bordered)

                Spacer()
            }
            .padding()
            .navigationTitle("Предпросмотр")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Готово") { dismiss() }
                }
            }
            .alert("Переименовать файл", isPresented: $showingRename) {
                TextField("Название", text: $itemName)
                Button("Сохранить") { library.rename(currentItem, to: itemName) }
                Button("Отмена", role: .cancel) { }
            } message: {
                Text("Изменится название в медиатеке, сам файл останется прежним.")
            }
        }
    }
}

private struct ImageDetailPreview: View {
    let url: URL

    var body: some View {
        Group {
            if let image = UIImage(contentsOfFile: url.path) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
            } else {
                ContentUnavailableView("Не удалось открыть изображение", systemImage: "photo")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: 470)
    }
}
