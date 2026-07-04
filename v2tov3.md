# Daily5 v2 to v3 Notes

## Scope

Daily5 v3 is a fresh SwiftUI and SwiftData rebuild for iOS 26+ on iPhone 16 Pro-class devices. We stopped preserving legacy Objective-C, FMDB, storyboard, launch image, old Core Data stack, and old migration assumptions. The goal became a small local-first app with five task slots, today-centered day navigation, fast editing, completion, and daily repeat behavior.

## Data and Persistence

The original v3 attempt hit a SwiftData/Core Data migration failure because `DailyTask.isDaily` was added as a required persisted property while existing rows did not have values for it. SwiftData tried to migrate the existing SQLite store, failed with `NSCocoaErrorDomain Code=134110`, and the app appeared slow or broken while the store repeatedly failed to load.

We corrected this in two ways. First, `isDaily` now has a model default so new rows and lightweight migrations have a valid value. Second, after deciding v3 starts fresh and does not need to preserve current device tasks, the app now owns an explicit `Application Support/Daily5.store` SwiftData store. It creates the Application Support directory before opening the store and, if opening fails, deletes the local store files and recreates them.

The root query was also narrowed. Instead of loading all saved tasks, `ContentView` queries only the visible date window: five days before today, today, and five days after. That keeps typing, focus changes, badge counts, and day navigation from reprocessing the full database.

## Launch and Performance

Initial launch from Xcode was much slower than launching directly from the device. We identified that much of the painful first-run time came from Xcode install/debug attach, console capture, debug runtime work, and first SwiftData store creation. User-facing launch after stopping Xcode was effectively instant, so we treated Xcode-attached launch time as lower priority.

We still removed unnecessary launch-adjacent work. Badge notification authorization and badge updates no longer run on first render. Badge count updates remain tied to task count changes. We also removed a drag-offset animation that ran continuously during day swipes, making drag tracking immediate instead of spring-animated on every gesture update.

## Layout and Keyboard

The app repeatedly logged `Invalid frame dimension (negative or non-finite)` around keyboard transitions. We found no fixed app window size, but there were view-level constraints that could fight keyboard resizing: exact GeometryReader height, editor min/max heights, top/bottom padding changes, and a text field with infinite max height.

We simplified the layout. `ContentView` no longer forces the day view to the GeometryReader's exact height. `DayView` removed the editor min-height and infinite text-field height. The date banner now keeps stable top padding when the keyboard appears, while the bottom dot row can still move above the keyboard. The keyboard toolbar button says `Save`, while the return key uses a normal return-style label.

Most remaining keyboard logs are system keyboard/autocorrection internals such as `TUIKeyboardCandidateMultiplexer` and `RTIInputSystemClient`. Those are not directly actionable unless we decide to disable more keyboard services.

## Navigation

The day window is explicitly `-5...5`, meaning five days before today, today, and five days after. The old center dot navigation control was replaced with a `Today` button. Left and right chevrons still move one day at a time and disable at the window edges.

## Gestures

We tried several dot gesture mappings. Double-tap completion caused selection delays and gesture conflicts. Long-press completion made hold gestures feel too intrusive. The final mapping is:

- Single tap: select a slot and focus editing.
- Double tap: mark a task complete/green.
- Hold then drag upward: mark a task as daily/repeating, or remove generated daily copies when repeated on a daily task.
- Plain hold: no completion action.

This keeps completion deliberate without making normal selection feel delayed, and keeps repeat as a deliberate hold-drag action.

## Settings

Settings was reduced to current v3 information and local data control. Legacy import was removed from the active flow. A `Delete All Data` action deletes all `DailyTask` rows from SwiftData. The previous destructive confirmation dialog was replaced with a simple centered `Deleted all data` notice after deletion because the dialog felt too heavy for this development-only local reset.

## Current Known Notes

The remaining `Invalid frame dimension` log may still appear during keyboard transitions, but the visible layout is improved and no longer crashes the date banner into the top. The slowest observed launch path is Xcode-attached install launch, while direct device launch is fast. The migration/store failure that originally made the app unusable is gone.

The last local verification build used:

```sh
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild -project Daily5.xcodeproj -scheme Daily5 -configuration Debug -destination generic/platform=iOS -derivedDataPath ./.DerivedData CODE_SIGNING_ALLOWED=NO build
```

and completed successfully.
