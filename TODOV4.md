# Daily5 V4 Ideas

## Product Direction

V4 should build on the v3 rewrite without reintroducing legacy complexity. Keep the five-slot daily model as the primary constraint, but make each slot more useful for habits, reminders, automations, and Apple platform integration.

## Settings Improvements

- Add a clearer settings structure: Data, Notifications, Appearance, Shortcuts, and About.
- Add task data counts so destructive actions are less ambiguous.
- Keep `Delete All Data`, but consider a safer two-step flow before public release.
- Add export/import for local backups before adding cloud sync.
- Add an option to reset only future generated daily tasks while keeping manually entered tasks.
- Add diagnostics: store location, app version, build number, and last successful data reset.

## Daily Alarms and Reminders

- Add per-slot daily alarm support.
- Allow a daily task to have optional reminder times, not just a repeat marker.
- Support quiet local notifications first; defer remote/cloud notification behavior.
- Add notification settings per task: off, once daily, multiple times daily, or custom schedule.
- Add snooze and complete-from-notification actions.
- Keep notification setup explicit so v3's fast launch does not regress.

## Multi-Item Daily Nodes

Some daily tasks are really small checklists. Add an optional sub-item mode inside a task slot.

Example: `Drink water`

- Goal: `4 cups`
- Sub-items: `[ ] [ ] [ ] [ ]`
- Completion can mean either all sub-items complete or the parent task manually marked done.
- The dot should visually distinguish partial progress from complete.
- Editing should stay lightweight; avoid turning Daily5 into a full nested task manager.
- Possible model: a `DailyTask` can have a `targetCount`, `completedCount`, and display label, rather than full child rows at first.

## App Intents and Shortcuts

Add proper App Intents so Daily5 works with Shortcuts, Siri, Spotlight, and automation flows.

Candidate intents:

- Add a task to today's next empty slot.
- Add a task to a specific date and slot.
- Complete a task by slot.
- Complete all sub-items for a task.
- Increment a daily counter task, such as one more cup of water.
- Mark a task as daily/repeating.
- Show today's Daily5.
- Get remaining task count for today.

Shortcuts should return useful results, not just open the app. For example, "Add Drink Water to Daily5" should report the slot used or that today's list is full.

## watchOS

Potential watchOS companion scope:

- Today's five slots only.
- Complication showing remaining count.
- Quick complete from the watch.
- Increment counter-style daily tasks, such as water cups.
- Local notification actions that sync back to the phone.
- Avoid full day navigation on watch until the phone experience is stable.

## iPadOS

Daily5 is not intended to become a full iPad productivity dashboard. If iPadOS support is added, keep it narrow:

- Slide Over-first layout.
- Compact single-day surface.
- No multi-column planner.
- Today and five-slot editing only by default.
- Consider Stage Manager only after Slide Over works cleanly.

## UI and Interaction

- Continue reducing keyboard-layout warnings.
- Consider a dedicated keyboard accessory with `Save`, previous slot, next slot, and dismiss.
- Improve daily/repeat affordance so hold-drag is discoverable without adding visible instructional copy to the main screen.
- Explore partial-progress visuals for counter tasks.
- Add haptics for completion, daily toggle, delete, and failed add when the day is full.

## Data and Sync

- Decide whether iCloud sync belongs in V4 or later.
- If iCloud is added, define conflict behavior for the five fixed slots before implementation.
- Add explicit schema versioning before adding sub-items or counters.
- Keep local-first launch fast even with notifications, intents, and watch support.

## Quality Checks

- Profile cold launch outside Xcode and from Xcode separately.
- Add focused tests around task saving, daily copy generation, deletion, and counter-style tasks.
- Verify keyboard behavior on iPhone 16 Pro and larger devices.
- Verify accessibility labels for slots, Today, settings, and notification actions.
- Verify App Intent behavior from Shortcuts before adding Siri phrasing.
