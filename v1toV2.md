# Daily5 v1 to v2 Notes

## Why We Walked Away

Daily5 v1 was an old Objective-C app built around storyboards, FMDB/SQLite, image assets for simple UI, legacy launch images, and a structure that no longer matched the desired product. It had accumulated enough age and platform friction that preserving it became more expensive than rebuilding the small core experience.

The app's useful idea was simple: five tasks per day, quick completion, and a short day window around today. The implementation around that idea was not simple. It carried old UIKit controller patterns, database helper code, Objective-C categories, bundled SQLite assumptions, and asset-based UI that made small changes slow and fragile.

We also considered keeping a migration/import path, but that added complexity before the new app behavior was stable. Since the current working assumption is a fresh start with no user data to preserve, the legacy import path was removed from the active product direction.

## v2 Direction

The v2 effort started as a modernization path: move toward SwiftUI, simplify the UI, preserve the five-slot daily task model, and decide whether the old data layer should be bridged or replaced. The target had already moved to modern iPhone/iOS expectations, so carrying old compatibility code was not useful.

During this phase, we identified the shape of the desired app:

- iPhone-only, modern iOS only.
- Five task slots per day.
- Today-centered navigation with days before and after.
- Fast inline editing.
- Clear completion state.
- Optional daily/repeating behavior.
- Local-first storage, with cloud sync deferred.

## What Did Not Survive

The following pieces were intentionally left behind:

- Objective-C app delegate and view controllers.
- Storyboard-based UI.
- FMDB and direct SQLite helpers.
- Legacy Core Data wrapper code.
- Old image-backed red/green circle assets.
- Legacy import UI as part of the default user flow.
- Old launch image and pre-modern asset assumptions.
- Broad backward compatibility work.

These were not removed because they were individually impossible to repair. They were removed because preserving them would slow down every new behavior while adding little value for a fresh iOS 26+ app.

## Shift to v3

v2 clarified the product and technical direction, but v3 became the actual clean rebuild. The v3 version moves the app to SwiftUI and SwiftData, uses code-drawn controls and SF Symbols, narrows persistence to the visible task window, and treats the app as a fresh local install rather than a legacy database migration.

The shift to v3 was mainly about reducing surface area:

- Keep the product behavior.
- Drop the legacy implementation.
- Optimize for the current target: iOS 26+ and iPhone 16 Pro-class devices.
- Solve interaction and performance issues in the new app instead of patching the old one.

The result is a smaller app with fewer hidden dependencies and a clearer path for future work.
