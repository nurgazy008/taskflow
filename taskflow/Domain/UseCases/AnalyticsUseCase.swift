//
//  AnalyticsUseCase.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

struct FinancialSummary {
    let totalIncome: Double
    let totalExpenses: Double
    let balance: Double
    let transactionsCount: Int
}

struct CategorySpending {
    let category: Category
    let amount: Double
    let percentage: Double
}

class AnalyticsUseCase {
    private let transactionRepository: TransactionRepository
    
    init(transactionRepository: TransactionRepository) {
        self.transactionRepository = transactionRepository
    }
    
    func getFinancialSummary() async throws -> FinancialSummary {
        let transactions = try await transactionRepository.getAllTransactions()
        
        let income = transactions
            .filter { $0.type == .income }
            .reduce(0) { $0 + $1.amount }
        
        let expenses = transactions
            .filter { $0.type == .expense }
            .reduce(0) { $0 + $1.amount }
        
        return FinancialSummary(
            totalIncome: income,
            totalExpenses: expenses,
            balance: income - expenses,
            transactionsCount: transactions.count
        )
    }
    
    func getCategorySpending() async throws -> [CategorySpending] {
        let transactions = try await transactionRepository.getAllTransactions()
        let expenseTransactions = transactions.filter { $0.type == .expense }
        let totalExpenses = expenseTransactions.reduce(0) { $0 + $1.amount }
        
        var categoryAmounts: [String: Double] = [:]
        
        for transaction in expenseTransactions {
            categoryAmounts[transaction.category.id, default: 0] += transaction.amount
        }
        
        return categoryAmounts.map { categoryId, amount in
            let category = expenseTransactions.first { $0.category.id == categoryId }?.category ?? Category.defaultCategories.last!
            let percentage = totalExpenses > 0 ? (amount / totalExpenses) * 100 : 0
            return CategorySpending(category: category, amount: amount, percentage: percentage)
        }.sorted { $0.amount > $1.amount }
    }
    
    func getMonthlySummary() async throws -> [String: FinancialSummary] {
        let transactions = try await transactionRepository.getAllTransactions()
        let calendar = Calendar.current
        
        var monthlyData: [String: [Transaction]] = [:]
        
        for transaction in transactions {
            let monthKey = calendar.dateComponents([.year, .month], from: transaction.date)
            let key = "\(monthKey.year!)-\(String(format: "%02d", monthKey.month!))"
            monthlyData[key, default: []].append(transaction)
        }
        
        return monthlyData.mapValues { transactions in
            let income = transactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
            let expenses = transactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
            return FinancialSummary(
                totalIncome: income,
                totalExpenses: expenses,
                balance: income - expenses,
                transactionsCount: transactions.count
            )
        }
    }
}
