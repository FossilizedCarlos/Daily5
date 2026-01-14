import Foundation
import CoreData

@objc(TaskEntity)
public final class TaskEntity: NSManagedObject {
}

extension TaskEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<TaskEntity> {
        NSFetchRequest<TaskEntity>(entityName: "TaskEntity")
    }

    @NSManaged public var id: UUID
    @NSManaged public var title: String
    @NSManaged public var taskDate: Date
    @NSManaged public var isCompleted: Bool
    @NSManaged public var taskIndex: Int16
    @NSManaged public var createdAt: Date
    @NSManaged public var modifiedAt: Date
}
