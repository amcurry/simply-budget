# Budget iOS Frontend (Polished - Natural Ambience)

This SwiftUI frontend is a polished, GitHub-ready skeleton for the Budget app.
It includes:
- Light + Dark mode with natural ambience theme (colors, components)
- Vision OCR helper for line-by-line receipts
- NetworkManager wired to the expected Node.js backend endpoints (/presign, /process-receipt)
- Core Data placeholder (for you to plug into persistent store)
- MIT License included

## Quick setup
1. Open Xcode and create a new SwiftUI project (or copy files into your existing project).
2. Add files from `Sources/` into your Xcode project.
3. Update `NetworkConfig.BASE_URL` to point to your backend.
4. Add the following Info.plist keys:
   - `NSPhotoLibraryUsageDescription`
   - `NSCameraUsageDescription`
5. Build and run on a physical device (required for Vision + PhotosPicker).
