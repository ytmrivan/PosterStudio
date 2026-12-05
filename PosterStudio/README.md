# Poster Studio

A starter iOS app for organizing wallpaper assets on iPhone.

## Current features

- Import images and videos from the Files app
- Import and locally store `.tendies` files
- Image and video preview
- Local library with delete support
- No account or cloud upload

## Important limitation

`.tendies` files are currently stored as files only. This project does **not** install or activate PosterBoard wallpapers, modify the system, or bypass iOS security protections. Applying system-level wallpapers requires a supported Apple API or a separately verified compatible method.

## Open in Xcode

1. Open `PosterStudio.xcodeproj` in Xcode on a Mac.
2. Select the `PosterStudio` target.
3. Set a unique Bundle Identifier.
4. Choose your Apple development team under **Signing & Capabilities**.
5. Connect your iPhone 13 and select it as the run destination.
6. Build and run.

The deployment target is iOS 17.0. The project has not yet been built or tested against iOS 27.3 Beta (24C5058a).

## GitHub

Create a new repository named `PosterStudio`, then add and push these project files. Do not commit personal signing credentials or provisioning profiles.
