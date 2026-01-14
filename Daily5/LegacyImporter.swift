import Foundation
@preconcurrency import CoreData
import SQLite3

struct LegacyImportResult {
    let imported: Int
    let skipped: Int
    let errors: [String]

    var summary: String {
        if !errors.isEmpty {
            return errors.joined(separator: "\n")
        }
        if imported == 0 && skipped == 0 {
            return "No legacy tasks found to import."
        }
        return "Imported \(imported) task(s), skipped \(skipped) task(s)."
    }
}

@MainActor
final class LegacyImporter {
    private struct LegacyRecord {
        let title: String
        let date: Date
        let index: Int
        let isCompleted: Bool
        let createdAt: Date?
        let modifiedAt: Date?
    }

    func importTasks(into context: NSManagedObjectContext) -> LegacyImportResult {
        guard let databaseURL = legacyDatabaseURL() else {
            return LegacyImportResult(imported: 0, skipped: 0, errors: ["Legacy Daily5DB not found in Documents."])
        }

        let recordsResult = readRecords(from: databaseURL)
        if !recordsResult.errors.isEmpty {
            return LegacyImportResult(imported: 0, skipped: 0, errors: recordsResult.errors)
        }

        let records = recordsResult.records
        if records.isEmpty {
            return LegacyImportResult(imported: 0, skipped: 0, errors: [])
        }

        var imported = 0
        var skipped = 0
        var errors: [String] = []

        for record in records {
            if taskExists(on: record.date, index: record.index, context: context) {
                skipped += 1
                continue
            }

            let task = TaskEntity(context: context)
            task.id = UUID()
            task.title = record.title
            task.taskDate = record.date
            task.taskIndex = Int16(record.index)
            task.isCompleted = record.isCompleted
            let now = Date()
            task.createdAt = record.createdAt ?? now
            task.modifiedAt = record.modifiedAt ?? now
            imported += 1
        }

        if context.hasChanges {
            do {
                try context.save()
            } catch {
                context.rollback()
                skipped += imported
                imported = 0
                errors.append("Failed to save imported tasks.")
            }
        }

        return LegacyImportResult(imported: imported, skipped: skipped, errors: errors)
    }

    private func legacyDatabaseURL() -> URL? {
        let fileManager = FileManager.default
        guard let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        let legacyURL = documentsURL.appendingPathComponent("Daily5DB")
        guard fileManager.fileExists(atPath: legacyURL.path) else {
            return nil
        }
        return legacyURL
    }

    private func readRecords(from url: URL) -> (records: [LegacyRecord], errors: [String]) {
        var db: OpaquePointer?
        guard sqlite3_open(url.path, &db) == SQLITE_OK else {
            let message = db.map { String(cString: sqlite3_errmsg($0)) } ?? "Unknown error"
            sqlite3_close(db)
            return ([], ["Unable to open legacy database: \(message)"])
        }
        defer { sqlite3_close(db) }

        let query = "select title, taskDate, taskIndex, isCompleted, dateCreated, dateModified from tasks"
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            let message = String(cString: sqlite3_errmsg(db))
            return ([], ["Unable to read legacy database: \(message)"])
        }
        defer { sqlite3_finalize(statement) }

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = TimeZone.current

        let timestampFormatter = DateFormatter()
        timestampFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        timestampFormatter.locale = Locale(identifier: "en_US_POSIX")
        timestampFormatter.timeZone = TimeZone.current

        let calendar = Calendar.current
        var records: [LegacyRecord] = []

        while sqlite3_step(statement) == SQLITE_ROW {
            guard let titleC = sqlite3_column_text(statement, 0),
                  let dateC = sqlite3_column_text(statement, 1) else {
                continue
            }
            let title = String(cString: titleC).trimmingCharacters(in: .whitespacesAndNewlines)
            if title.isEmpty {
                continue
            }
            let dateString = String(cString: dateC)
            guard let date = dateFormatter.date(from: dateString) else {
                continue
            }
            let index = Int(sqlite3_column_int(statement, 2))
            if !(0..<5).contains(index) {
                continue
            }
            let isCompleted = sqlite3_column_int(statement, 3) == 1

            var createdAt: Date?
            if let createdC = sqlite3_column_text(statement, 4) {
                createdAt = timestampFormatter.date(from: String(cString: createdC))
            }
            var modifiedAt: Date?
            if let modifiedC = sqlite3_column_text(statement, 5) {
                modifiedAt = timestampFormatter.date(from: String(cString: modifiedC))
            }

            let dayStart = calendar.startOfDay(for: date)
            records.append(LegacyRecord(title: title, date: dayStart, index: index, isCompleted: isCompleted, createdAt: createdAt, modifiedAt: modifiedAt))
        }

        return (records, [])
    }

    private func taskExists(on date: Date, index: Int, context: NSManagedObjectContext) -> Bool {
        let request = NSFetchRequest<NSFetchRequestResult>(entityName: "TaskEntity")
        request.fetchLimit = 1
        request.predicate = NSPredicate(format: "taskDate == %@ AND taskIndex == %d", date as NSDate, index)
        do {
            let count = try context.count(for: request)
            return count > 0
        } catch {
            return false
        }
    }
}
