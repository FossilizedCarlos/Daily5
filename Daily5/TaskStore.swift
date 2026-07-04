import Foundation
import SwiftData
import UserNotifications

@MainActor
enum DailyTaskStore {
    static let visibleDayOffsets = Array(-5...5)
    static let taskSlots = Array(0..<5)

    static func slots(from tasks: [DailyTask]) -> [TaskSlot] {
        var slots = taskSlots.map { TaskSlot(index: $0, task: nil) }
        for task in tasks where taskSlots.contains(task.slotIndex) {
            slots[task.slotIndex] = TaskSlot(index: task.slotIndex, task: task)
        }
        return slots
    }

    static func tasks(on dayStart: Date, from tasks: [DailyTask], calendar: Calendar = .current) -> [DailyTask] {
        tasks.filter { calendar.isDate($0.dayStart, inSameDayAs: dayStart) }
            .sorted { $0.slotIndex < $1.slotIndex }
    }

    @discardableResult
    static func saveTask(title: String, dayStart: Date, slotIndex: Int, existing: DailyTask?, context: ModelContext) -> DailyTask? {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)

        if let existing, existing.title == trimmed {
            return existing
        }

        if trimmed.isEmpty {
            if let existing {
                context.delete(existing)
                save(context)
            }
            return nil
        }

        let task = existing ?? DailyTask(dayStart: dayStart, slotIndex: slotIndex, title: trimmed)
        task.dayStart = dayStart
        task.slotIndex = slotIndex
        task.title = trimmed
        task.modifiedAt = Date()

        if existing == nil {
            context.insert(task)
        }

        save(context)
        return task
    }

    static func toggleCompletion(for task: DailyTask, context: ModelContext) {
        task.isCompleted.toggle()
        task.modifiedAt = Date()
        save(context)
    }

    static func toggleDailyForward(for task: DailyTask, allTasks: [DailyTask], context: ModelContext, calendar: Calendar = .current) {
        let sourceDay = calendar.startOfDay(for: task.dayStart)
        let title = task.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        if task.isDaily {
            task.isDaily = false
            task.modifiedAt = Date()
            for copiedTask in matchingDailyCopies(after: sourceDay, slotIndex: task.slotIndex, title: title, allTasks: allTasks, calendar: calendar) {
                context.delete(copiedTask)
            }
            save(context)
            return
        }

        task.isDaily = true
        task.modifiedAt = Date()

        let today = calendar.startOfDay(for: Date())
        let latestVisibleDay = calendar.date(byAdding: .day, value: visibleDayOffsets.last ?? 5, to: today) ?? today
        guard sourceDay < latestVisibleDay else {
            save(context)
            return
        }

        var day = calendar.date(byAdding: .day, value: 1, to: sourceDay) ?? sourceDay
        while day <= latestVisibleDay {
            if let existing = taskOn(day, slotIndex: task.slotIndex, allTasks: allTasks, calendar: calendar) {
                if existing.title.trimmingCharacters(in: .whitespacesAndNewlines) == title {
                    existing.isDaily = true
                    existing.modifiedAt = Date()
                }
            } else {
                context.insert(DailyTask(dayStart: day, slotIndex: task.slotIndex, title: title, isDaily: true))
            }

            guard let nextDay = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = nextDay
        }

        save(context)
    }

    static func remainingTodayCount(from tasks: [DailyTask], calendar: Calendar = .current) -> Int {
        tasks.filter {
            calendar.isDateInToday($0.dayStart)
                && !$0.isCompleted
                && !$0.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }.count
    }

    static func requestBadgeAuthorizationIfNeeded() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .notDetermined else { return }
        _ = try? await center.requestAuthorization(options: [.badge])
    }

    static func updateBadge(count: Int) {
        UNUserNotificationCenter.current().setBadgeCount(count) { _ in }
    }

    private static func taskOn(_ dayStart: Date, slotIndex: Int, allTasks: [DailyTask], calendar: Calendar) -> DailyTask? {
        allTasks.first {
            $0.slotIndex == slotIndex && calendar.isDate($0.dayStart, inSameDayAs: dayStart)
        }
    }

    private static func matchingDailyCopies(after sourceDay: Date, slotIndex: Int, title: String, allTasks: [DailyTask], calendar: Calendar) -> [DailyTask] {
        allTasks.filter {
            $0.isDaily
                && $0.slotIndex == slotIndex
                && $0.dayStart > sourceDay
                && $0.title.trimmingCharacters(in: .whitespacesAndNewlines) == title
        }
    }

    private static func save(_ context: ModelContext) {
        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save Daily5 task changes: \(error)")
        }
    }
}
