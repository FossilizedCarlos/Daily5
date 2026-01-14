import CoreData

@MainActor
final class PersistenceController: @unchecked Sendable {
    static let shared = PersistenceController()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        let model = Self.makeModel()
        container = NSPersistentContainer(name: "Daily5Model", managedObjectModel: model)

        if let description = container.persistentStoreDescriptions.first, inMemory {
            description.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                assertionFailure("Unresolved Core Data error: \(error), \(error.userInfo)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.undoManager = nil
        container.viewContext.mergePolicy = NSMergePolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
    }

    private static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let entity = NSEntityDescription()
        entity.name = "TaskEntity"
        entity.managedObjectClassName = NSStringFromClass(TaskEntity.self)

        let id = NSAttributeDescription()
        id.name = "id"
        id.attributeType = .UUIDAttributeType
        id.isOptional = false

        let title = NSAttributeDescription()
        title.name = "title"
        title.attributeType = .stringAttributeType
        title.isOptional = false

        let taskDate = NSAttributeDescription()
        taskDate.name = "taskDate"
        taskDate.attributeType = .dateAttributeType
        taskDate.isOptional = false

        let isCompleted = NSAttributeDescription()
        isCompleted.name = "isCompleted"
        isCompleted.attributeType = .booleanAttributeType
        isCompleted.isOptional = false

        let taskIndex = NSAttributeDescription()
        taskIndex.name = "taskIndex"
        taskIndex.attributeType = .integer16AttributeType
        taskIndex.isOptional = false

        let createdAt = NSAttributeDescription()
        createdAt.name = "createdAt"
        createdAt.attributeType = .dateAttributeType
        createdAt.isOptional = false

        let modifiedAt = NSAttributeDescription()
        modifiedAt.name = "modifiedAt"
        modifiedAt.attributeType = .dateAttributeType
        modifiedAt.isOptional = false

        entity.properties = [id, title, taskDate, isCompleted, taskIndex, createdAt, modifiedAt]

        model.entities = [entity]
        return model
    }
}
