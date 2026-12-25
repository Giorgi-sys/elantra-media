# Elantra Media — iPhone prototype

Separate native SwiftUI prototype; the existing GitHub Pages PWA is unchanged.

Features: Safari-based web browsing, official YouTube website/search, local bookmarks.
No custom advertising, trackers, accounts, or backend. External websites may display their own advertising.
This is a phone-only prototype; it does not support CarPlay, mirroring, or bypassing vehicle safety controls. Do not view videos while driving.

## Build locally (macOS)
Install Xcode and XcodeGen, then run:
```
cd native-ios
xcodegen generate
open ElantraMedia.xcodeproj
```

The CI workflow builds for the iOS simulator without signing. The resulting simulator app is **not** an installable IPA for a physical iPhone. Device signing, testing, and release are not part of this prototype.
