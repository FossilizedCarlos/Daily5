# Daily5

Daily5 is a deliberately small daily task app. Each day has five task slots, centered on today with five days before and five days after available for planning and review.

## Current Direction

- iOS 26+.
- iPhone 16 Pro-class devices and newer.
- SwiftUI app lifecycle.
- SwiftData local store.
- Fresh-start v3 data model; legacy Objective-C/FMDatabase/Core Data migration paths are no longer active.
- Local-first behavior for now. Cloud sync and cross-device surfaces are future work.

## Core Behavior

- Single tap a slot to select and edit it.
- Double tap a filled slot to mark it complete or incomplete.
- Hold a slot and drag upward to mark it as daily/repeating through the visible future window.
- Use the left/right controls to move by day.
- Use `Today` to return to the current day.
- Delete all task text in a selected slot to remove that task.

## Project Notes

- `Daily5App.swift` configures the SwiftData container.
- `ContentView.swift` owns day navigation and the visible task query window.
- `DayView.swift` owns the five-slot editing UI.
- `TaskStore.swift` contains task save, completion, repeat, and count helpers.
- `TaskCircleView.swift` draws the slot indicators directly in SwiftUI.
- `v1toV2.md` explains why the legacy implementation was abandoned.
- `v2tov3.md` documents the current v3 rebuild decisions and fixes.

## Verification

The current local build check is:

```sh
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -project Daily5.xcodeproj -scheme Daily5 -configuration Debug -destination generic/platform=iOS -derivedDataPath ./.DerivedData CODE_SIGNING_ALLOWED=NO build
```
