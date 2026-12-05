# Poster Studio

Native SwiftUI iOS app for keeping a local collection of wallpaper assets.

## Features
- Import images, videos and .tendies files from Files
- Local-only file storage (no account or cloud upload)
- Image and video preview
- Search and filter by media type
- Favorites, rename and delete
- Share/export an imported original file
- Existing library metadata migrates safely: old entries default to not-favorite

## Open in Xcode
1. Open `PosterStudio.xcodeproj` on a Mac with Xcode.
2. Select the `PosterStudio` target.
3. Set your own Bundle Identifier and select your Apple Development Team.
4. Select an iPhone simulator or your iPhone 13 and Build/Run.

Deployment target: iOS 17.0.

## .tendies and system wallpaper activation
The app currently recognizes and stores `.tendies` files, but their internal format has not been documented or verified. It does not unpack, modify, install, or activate them. Send a sample file and its source/format specification to implement a safe parser.

iOS does not provide ordinary third-party apps with a public API to silently set arbitrary video/live wallpapers. Poster Studio therefore offers preview and file management rather than claiming unsupported system integration.

## Build status
The source is committed to GitHub. A macOS/Xcode build and on-device test are still required; this environment cannot certify an iPhone build.
