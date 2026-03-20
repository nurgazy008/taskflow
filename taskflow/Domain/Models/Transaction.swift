//
//  Transaction.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

/// Describes how important a transaction is inside the app.
/// This is similar to task priority in a task manager.
enum TransactionPriority: String, Codable, CaseIterable, Identifiable {
    case low
    case medium
    case high
    
    var id: String { rawValue }
    
    /// Human‑readable label for the UI.
    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }
}

struct Transaction: Identifiable, Codable {
    let id: String
    var amount: Double
    var category: Category
    var description: String
    var date: Date
    var type: TransactionType
    
    /// New property to support a simple priority system.
    var priority: TransactionPriority

    /// Subtasks belonging to this transaction (used for the subtasks feature).
    var subtasks: [Subtask] = []

    /// Derived data for subtasks progress.
    var completedSubtasksCount: Int { subtasks.filter { $0.isCompleted }.count }
    var totalSubtasksCount: Int { subtasks.count }
    var subtasksProgressText: String {
        "\(completedSubtasksCount)/\(totalSubtasksCount)"
    }
    
    init(
        id: String = UUID().uuidString,
        amount: Double,
        category: Category,
        description: String,
        date: Date = Date(),
        type: TransactionType,
        priority: TransactionPriority = .medium,
        subtasks: [Subtask] = []
    ) {
        self.id = id
        self.amount = amount
        self.category = category
        self.description = description
        self.date = date
        self.type = type
        self.priority = priority
        self.subtasks = subtasks
    }
}

enum TransactionType: String, Codable, CaseIterable {
    case income = "Income"
    case expense = "Expense"
    
    var icon: String {
        switch self {
        case .income: return "arrow.down.circle.fill"
        case .expense: return "arrow.up.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .income: return "green"
        case .expense: return "red"
        }
    }
}
