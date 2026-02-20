//
//  Transaction.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

struct Transaction: Identifiable, Codable {
    let id: String
    var amount: Double
    var category: Category
    var description: String
    var date: Date
    var type: TransactionType
    
    init(id: String = UUID().uuidString, amount: Double, category: Category, description: String, date: Date = Date(), type: TransactionType) {
        self.id = id
        self.amount = amount
        self.category = category
        self.description = description
        self.date = date
        self.type = type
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
