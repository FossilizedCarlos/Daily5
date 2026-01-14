import Foundation
@preconcurrency import CoreData
import UserNotifications

@MainActor
final class TaskStore: ObservableObject, @unchecked Sendable {
    @MainActor static let shared = TaskStore()

    private let context: NSManagedObjectContext
    private let calendar: Calendar
    private let importer = LegacyImporter()

    init(context: NSManagedObjectContext, calendar: Calendar = .current) {
        self.context = context
        self.calendar = calendar
    }

    convenience init() {
        self.init(context: PersistenceController.shared.container.viewContext, calendar: .current)
    }

    func slots(from tasks: [TaskEntity]) -> [TaskSlot] {
        var slots = (0..<5).map { TaskSlot(index: $0, task: nil) }
        for task in tasks {
            let index = Int(task.taskIndex)
            guard (0..<5).contains(index) else { continue }
            slots[index] = TaskSlot(index: index, task: task)
        }
        return slots
    }

    func saveTask(title: String, for date: Date, index: Int, existing: TaskEntity?) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let dayStart = calendar.startOfDay(for: date)
        if trimmed.isEmpty {
            if let existing {
                context.delete(existing)
            }
        } else {
            let task = existing ?? TaskEntity(context: context)
            if existing == nil {
                task.id = UUID()
                task.isCompleted = false
                task.createdAt = Date()
            }
            task.title = trimmed
            task.taskDate = dayStart
            task.taskIndex = Int16(index)
            task.modifiedAt = Date()
        }

        Self.saveContext(context)

        updateBadgeForToday()
    }

    func toggleCompletion(for task: TaskEntity) {
        task.isCompleted.toggle()
        task.modifiedAt = Date()
        Self.saveContext(context)

        updateBadgeForToday()
    }

    func updateBadgeForToday() {
        let (start, end) = dayBounds(for: Date())
        let container = PersistenceController.shared.container
        container.performBackgroundTask { context in
            let request = NSFetchRequest<NSFetchRequestResult>(entityName: "TaskEntity")
            request.predicate = NSPredicate(format: "taskDate >= %@ AND taskDate < %@ AND isCompleted == NO AND title != ''", start as NSDate, end as NSDate)
            let count = (try? context.count(for: request)) ?? 0
            UNUserNotificationCenter.current().setBadgeCount(count) { _ in }
        }
    }

    func requestBadgeAuthorizationIfNeeded() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            guard settings.authorizationStatus == .notDetermined else { return }
            UNUserNotificationCenter.current().requestAuthorization(options: [.badge]) { _, _ in }
        }
    }

    func importLegacyData() -> LegacyImportResult {
        let result = importer.importTasks(into: context)
        if result.imported > 0 {
            updateBadgeForToday()
        }
        return result
    }

    private func dayBounds(for date: Date) -> (Date, Date) {
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start
        return (start, end)
    }

    private static func saveContext(_ context: NSManagedObjectContext) {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save Core Data context: \(error)")
        }
    }
}
