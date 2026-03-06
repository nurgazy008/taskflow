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

struct DailyTrendPoint {
    let date: Date
    let income: Double
    let expenses: Double
    let balance: Double
}

struct WeeklyTrendPoint {
    let year: Int
    let weekOfYear: Int
    let income: Double
    let expenses: Double
    let balance: Double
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

    /// Returns a simple day‑by‑day trend for the last N days.
    func getDailyTrend(lastNDays: Int = 7) async throws -> [DailyTrendPoint] {
        let transactions = try await transactionRepository.getAllTransactions()
        let calendar = Calendar.current
        
        let startDate = calendar.date(byAdding: .day, value: -lastNDays + 1, to: Date()) ?? Date()
        let filtered = transactions.filter { $0.date >= calendar.startOfDay(for: startDate) }
        
        var buckets: [Date: [Transaction]] = [:]
        for t in filtered {
            let day = calendar.startOfDay(for: t.date)
            buckets[day, default: []].append(t)
        }
        
        let sortedDays = buckets.keys.sorted()
        return sortedDays.map { day in
            let dayTransactions = buckets[day] ?? []
            let income = dayTransactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
            let expenses = dayTransactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
            return DailyTrendPoint(date: day, income: income, expenses: expenses, balance: income - expenses)
        }
    }
    
    /// Returns a simple week‑by‑week trend for the last N weeks.
    func getWeeklyTrend(lastNWeeks: Int = 4) async throws -> [WeeklyTrendPoint] {
        let transactions = try await transactionRepository.getAllTransactions()
        let calendar = Calendar.current
        
        let startDate = calendar.date(byAdding: .weekOfYear, value: -lastNWeeks + 1, to: Date()) ?? Date()
        let filtered = transactions.filter { $0.date >= startDate }
        
        struct Key: Hashable {
            let year: Int
            let weekOfYear: Int
        }
        
        var buckets: [Key: [Transaction]] = [:]
        for t in filtered {
            let comps = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: t.date)
            let key = Key(year: comps.yearForWeekOfYear ?? 0, weekOfYear: comps.weekOfYear ?? 0)
            buckets[key, default: []].append(t)
        }
        
        let sortedKeys = buckets.keys.sorted { lhs, rhs in
            if lhs.year == rhs.year {
                return lhs.weekOfYear < rhs.weekOfYear
            }
            return lhs.year < rhs.year
        }
        
        return sortedKeys.map { key in
            let weekTransactions = buckets[key] ?? []
            let income = weekTransactions.filter { $0.type == .income }.reduce(0) { $0 + $1.amount }
            let expenses = weekTransactions.filter { $0.type == .expense }.reduce(0) { $0 + $1.amount }
            return WeeklyTrendPoint(
                year: key.year,
                weekOfYear: key.weekOfYear,
                income: income,
                expenses: expenses,
                balance: income - expenses
            )
        }
    }
}
