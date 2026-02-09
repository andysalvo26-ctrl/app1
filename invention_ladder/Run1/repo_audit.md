# Repo Audit

## Repo root + remote
- Repo root path: `/Users/andysalvo_1/Documents/GitHub/app1`
- `pwd`: `/Users/andysalvo_1/Documents/GitHub/app1`
- `git rev-parse --show-toplevel`: `/Users/andysalvo_1/Documents/GitHub/app1`
- Remote:
  - `origin https://github.com/andysalvo26-ctrl/app1.git (fetch)`
  - `origin https://github.com/andysalvo26-ctrl/app1.git (push)`
- Git status (`git status -sb`):
  - `## No commits yet on main...origin/main [gone]`
  - Untracked: `README.md`, `invention_ladder/`, `ios/`, `mvp_blitz/`, `research/`, `supabase/`

## Directory map (top-level)
From `ls -la` and `find . -maxdepth 2 -type d -print`:
- `.git/`
- `invention_ladder/`
- `ios/`
  - `ios/Baseline/`
- `mvp_blitz/`
- `research/`
- `supabase/`
  - `supabase/functions/`
  - `supabase/migrations/`

## iOS projects found + schemes
### Found
- Xcode project: `ios/Baseline/Baseline.xcodeproj`
- Nested workspace path found by `find`: `ios/Baseline/Baseline.xcodeproj/project.xcworkspace`

### `xcodebuild -list` results
- `xcodebuild -list -project ios/Baseline/Baseline.xcodeproj`
  - Targets: `Baseline`
  - Build Configurations: `Debug`, `Release`
  - Schemes: `Baseline`
- `xcodebuild -list -workspace ios/Baseline/Baseline.xcodeproj/project.xcworkspace`
  - Fails with: `is not a workspace file` (nested project workspace path is not usable as a standalone workspace input).

### Scheme sharing status
- Shared scheme file exists: `ios/Baseline/Baseline.xcodeproj/xcshareddata/xcschemes/Baseline.xcscheme`
- Conclusion: scheme `Baseline` is shared.

## ios/Baseline specifics
- Main app target: `Baseline`
- Product type: iOS app (`com.apple.product-type.application`)
- Bundle ID: `com.baseline.app`
- Deployment target: `iOS 16.0`
- Swift version: `5.0`
- Supported platforms: `iphoneos iphonesimulator`
- Target dependencies: none (`dependencies = ()` in `PBXNativeTarget`)

### Entry point and root navigation
- App entry point: `ios/Baseline/Baseline/BaselineApp.swift`
- Root view: `ios/Baseline/Baseline/Views/RootView.swift`
- Navigation/state switch lives in `RootView` via `AppViewModel.Screen` (`welcome`, `checkIn`, `summary`, `guidance`, `preferences`).

### Existing layers reusable for tonight
- Networking layer: `ios/Baseline/Baseline/Networking/APIClient.swift`
  - Uses `URLSession` + typed request/response models.
  - Calls Supabase Edge Functions (`get_guidance`, `save_preferences`, `get_preferences`) via anon key.
- Config layer: `ios/Baseline/Baseline/AppConfig.swift`
  - Contains Supabase URL and anon key.
- Session/auth-adjacent local identity: `ios/Baseline/Baseline/SessionManager.swift`
  - Generates/persists local `sessionId` in `UserDefaults`.
- Local storage/cache: `ios/Baseline/Baseline/LocalStore.swift`
  - Stores guidance/preferences cache in `UserDefaults`.
- View orchestration/state: `ios/Baseline/Baseline/AppViewModel.swift`
  - Handles async fetch/save with offline fallback behavior.

## Dependencies found (SPM/CocoaPods/Cartfile)
- `Package.swift`: none found (maxdepth 5)
- `Podfile`: none found (maxdepth 5)
- `Cartfile`: none found (maxdepth 5)
- In-source imports under `ios/Baseline/Baseline`: only `SwiftUI` and `Foundation`.

## Reuse vs new target call
- **Call: Reuse existing `Baseline` target.**
- **Justification (1 sentence):** it already compiles as a single shared-scheme iOS app with working root flow, Supabase function networking, local session/cache layers, and zero external dependency manager overhead.
