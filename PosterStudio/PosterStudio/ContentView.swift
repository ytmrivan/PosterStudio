import SwiftUI
import UniformTypeIdentifiers
import AVKit
import UIKit

struct ContentView: View {
    @EnvironmentObject private var library: WallpaperLibrary
    @State private var showingImporter = false
    @State private var selectedItem: WallpaperItem?
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            libraryScreen
                .tabItem { Label("Медиатека", systemImage: "square.grid.2x2") }
                .tag(0)

            importScreen
                .tabItem { Label("Импорт", systemImage: "plus.circle") }
                .tag(1)

            aboutScreen
                .tabItem { Label("О проекте", systemImage: "info.circle") }
                .tag(2)
        }
        .tint(.cyan)
        .sheet(item: $selectedItem) { item in
            WallpaperDetailView(item: item)
                .environmentObject(library)
        }
        .alert("Ошибка импорта", isPresented: Binding(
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
                    ContentUnavailableView(
                        "Пока пусто",
                        systemImage: "photo.on.rectangle.angled",
                        description: Text("Добавь изображения, видео или файлы .tendies через вкладку «Импорт».")
                    )
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                            ForEach(library.items) { item in
                                Button {
                                    selectedItem = item
                                } label: {
                                    WallpaperTile(item: item, url: library.fileURL(for: item))
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button("Удалить", role: .destructive) {
                                        library.delete(item)
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .background(Color(uiColor: .systemBackground))
            .navigationTitle("Poster Studio")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingImporter = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.image, .movie, .data],
                allowsMultipleSelection: true
            ) { result in
                if case .success(let urls) = result {
                    library.importFiles(urls)
                } else if case .failure(let error) = result {
                    library.importError = error.localizedDescription
                }
            }
        }
    }

    private var importScreen: some View {
        NavigationStack {
            VStack(spacing: 18) {
                Image(systemName: "square.and.arrow.down.on.square")
                    .font(.system(size: 48, weight: .light))
                    .foregroundStyle(.cyan)
                Text("Добавь свои материалы")
                    .font(.title2.bold())
                Text("Импортируй изображения, видео и файлы .tendies из приложения «Файлы». Материалы сохраняются локально на iPhone.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                Button {
                    showingImporter = true
                } label: {
                    Label("Выбрать файлы", systemImage: "folder")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.cyan)
                .padding(.horizontal, 28)
                Text("Важно: импорт .tendies пока означает только хранение файла. Приложение не устанавливает PosterBoard и не обходит ограничения iOS.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                Spacer()
            }
            .padding(.top, 48)
            .navigationTitle("Импорт")
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.image, .movie, .data],
                allowsMultipleSelection: true
            ) { result in
                if case .success(let urls) = result {
                    library.importFiles(urls)
                    selectedTab = 0
                } else if case .failure(let error) = result {
                    library.importError = error.localizedDescription
                }
            }
        }
    }

    private var aboutScreen: some View {
        NavigationStack {
            List {
                Section("Poster Studio") {
                    LabeledContent("Версия", value: "0.1.0")
                    LabeledContent("Хранение", value: "Локально на устройстве")
                    LabeledContent("Платформа", value: "iPhone / SwiftUI")
                }
                Section("Что уже работает") {
                    Label("Импорт фото и видео", systemImage: "checkmark.circle.fill")
                    Label("Импорт и хранение .tendies", systemImage: "checkmark.circle.fill")
                    Label("Предпросмотр видео", systemImage: "checkmark.circle.fill")
                    Label("Коллекция и удаление файлов", systemImage: "checkmark.circle.fill")
                }
                Section("Ограничения") {
                    Text("Приложение не активирует системные PosterBoard-обои. Для этого нужны поддерживаемые Apple механизмы или совместимый системный метод. Совместимость с iOS 27.3 Beta на устройстве пока не проверена.")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("О проекте")
        }
    }
}

private struct WallpaperTile: View {
    let item: WallpaperItem
    let url: URL

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 16).fill(.white.opacity(0.07))
                if item.kind == .image, let image = UIImage(contentsOfFile: url.path) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 190)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                } else {
                    VStack(spacing: 10) {
                        Image(systemName: iconName)
                            .font(.system(size: 34))
                            .foregroundStyle(.cyan)
                        Text(item.kind.rawValue.uppercased())
                            .font(.caption2.bold())
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(height: 190)
            Text(item.name)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
            Text(item.kind.rawValue.capitalized)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var iconName: String {
        switch item.kind {
        case .video: return "play.rectangle"
        case .tendies: return "shippingbox"
        case .image: return "photo"
        case .other: return "doc"
        }
    }
}

private struct WallpaperDetailView: View {
    @EnvironmentObject private var library: WallpaperLibrary
    @Environment(\.dismiss) private var dismiss
    let item: WallpaperItem

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                if item.kind == .image, let image = UIImage(contentsOfFile: library.fileURL(for: item).path) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                } else if item.kind == .video {
                    VideoPlayer(player: AVPlayer(url: library.fileURL(for: item)))
                        .clipShape(RoundedRectangle(cornerRadius: 18))
                        .frame(maxHeight: 420)
                } else {
                    Image(systemName: item.kind == .tendies ? "shippingbox" : "doc")
                        .font(.system(size: 64))
                        .foregroundStyle(.cyan)
                    Text(item.kind == .tendies
                         ? "Файл .tendies сохранён. Просмотр и применение пока не реализованы."
                         : "Предпросмотр для этого типа файла недоступен.")
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }
                Text(item.name).font(.headline)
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
        }
    }
}