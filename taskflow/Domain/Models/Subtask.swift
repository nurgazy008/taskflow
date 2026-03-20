import Foundation

/// Represents a single subtask inside a parent task/transaction.
struct Subtask: Identifiable, Codable, Equatable {
    let id: String
    var title: String
    var isCompleted: Bool

    init(
        id: String = UUID().uuidString,
        title: String,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
    }
}

