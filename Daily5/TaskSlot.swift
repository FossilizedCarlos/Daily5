import Foundation

struct TaskSlot: Identifiable {
    let index: Int
    let task: TaskEntity?

    var id: Int { index }
    var title: String { task?.title ?? "" }
    var isCompleted: Bool { task?.isCompleted ?? false }
    var isPlaceholder: Bool { task == nil }
}
