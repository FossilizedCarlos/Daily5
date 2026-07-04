# Daily5 V3 Rebuild

## Direction
- Target only iPhone 16 Pro-class devices on iOS 26.
- Preserve the essence of the original app: five daily tasks, an 11-day swipe window, quick editing, and completion dots.
- Remove the legacy Objective-C, SQLite, storyboard, launch image, and Core Data migration path.
- Keep the app local-first for now; revisit iCloud only after Apple developer account provisioning is unblocked.

## Completed
- Rebuilt the app as a small SwiftUI app using a SwiftData `DailyTask` model.
- Simplified the project to one app target with Swift source files only.
- Replaced image-backed circles and gear assets with SwiftUI shapes and SF Symbols.
- Removed the old test target and stale scheme references.
- Removed legacy Objective-C, FMDB, storyboard, launch image, and SQLite files from the active app.
- Set the project for iOS 26 with an iPhone-only target.
- Reworked badge updates through `UNUserNotificationCenter.setBadgeCount`.
- Reduced page mounting to the selected day plus adjacent days to keep launch, typing, and taps lighter.
- Replaced the dynamic `TabView` pager with a single active day plus drag navigation to avoid remounting pages mid-interaction.
- Made the editor default to slot 1, focus reliably when a dot is tapped, and save drafts when leaving a day.
- Reworked dot gestures so single-tap selection and double-tap completion no longer fight through competing gesture modifiers.
- Increased editor placeholder, typed text, empty-dot, and slot-indicator contrast after the screen recording showed the text was too faint.
- Replaced double-tap completion with long-press completion so normal dot selection does not wait for the double-tap timeout.
- Added daily task promotion: hold a dot and drag upward to mark it daily and copy matching tasks forward through the visible future window; repeat the gesture on a daily task to remove generated daily copies.

## Current Implementation
- `Daily5App.swift` owns the SwiftUI lifecycle and SwiftData model container.
- `ContentView.swift` provides the full-screen page container and badge refresh hooks.
- `DayView.swift` owns the five-slot daily editing surface.
- `TaskStore.swift` keeps task-slot, save, toggle, and badge-count logic out of the view body.
- `TaskCircleView.swift` draws the dots directly instead of loading legacy image assets.

## Next Checks
- Run a clean device install to make sure old bundled assets and stale app data are gone.
- Profile launch, typing, and taps on device with Instruments if the new SwiftData build still feels slow.
- Decide whether to reintroduce iCloud sync after accepting the latest Apple Program License Agreement and fixing provisioning.
