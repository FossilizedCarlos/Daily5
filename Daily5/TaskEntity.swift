import Foundation
import SwiftData

@Model
final class DailyTask {
    @Attribute(.unique) var id: UUID
    var dayStart: Date
    var slotIndex: Int
    var title: String
    var isCompleted: Bool
    var isDaily: Bool = false
    var createdAt: Date
    var modifiedAt: Date

    init(dayStart: Date, slotIndex: Int, title: String, isCompleted: Bool = false, isDaily: Bool = false) {
        let now = Date()
        self.id = UUID()
        self.dayStart = dayStart
        self.slotIndex = slotIndex
        self.title = title
        self.isCompleted = isCompleted
        self.isDaily = isDaily
        self.createdAt = now
        self.modifiedAt = now
    }
}
