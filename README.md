# Poster Studio

**Poster Studio** is a native SwiftUI iOS app for managing a personal wallpaper collection on iPhone.

## Implemented
- Import supported images, videos and `.tendies` files from the Files app
- Store imported originals locally on the device
- Grid library with image thumbnails and video/file type indicators
- Search by name and filters for photos, videos, Tendies and favorites
- Persistent favorites
- Rename library entries without changing the original file
- Preview images and play imported videos
- Share/export the original imported file
- Delete imported files
- Backward-compatible library metadata decoding

## Open in Xcode
1. On a Mac, open `PosterStudio/PosterStudio.xcodeproj`.
2. Select the `PosterStudio` target.
3. Set a unique Bundle Identifier and choose your Apple Development Team.
4. Select an iPhone simulator or your iPhone 13 and build/run.

Minimum deployment target: iOS 17.0.

## Important limitations
- The `.tendies` extension is recognized and the file is stored unchanged. Its internal format has not yet been identified, so parsing or applying it is not implemented. A real sample file and its format/source are needed.
- iOS does not expose a public API for an ordinary third-party app to silently apply arbitrary video/live wallpapers as system wallpapers. The app provides local management and preview rather than claiming unsupported system integration.
- A macOS GitHub Actions workflow builds the project for the iOS Simulator. A successful simulator build is not a substitute for testing on a physical iPhone.

## Privacy
Imported files and library metadata stay in the app's local Documents directory. No account or cloud upload is implemented.
