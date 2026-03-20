//
//  TransactionUseCase.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

class TransactionUseCase {
    private let transactionRepository: TransactionRepository
    private let notificationService: NotificationService
    
    init(transactionRepository: TransactionRepository, notificationService: NotificationService = .shared) {
        self.transactionRepository = transactionRepository
        self.notificationService = notificationService
    }
    
    func getAllTransactions() async throws -> [Transaction] {
        return try await transactionRepository.getAllTransactions()
    }
    
    func createTransaction(_ transaction: Transaction) async throws {
        guard transaction.amount > 0 else {
            throw TransactionError.invalidAmount
        }
        try await transactionRepository.createTransaction(transaction)
        // Schedule a reminder for important (high‑priority) transactions.
        notificationService.scheduleReminder(for: transaction)
    }
    
    func updateTransaction(_ transaction: Transaction) async throws {
        guard transaction.amount > 0 else {
            throw TransactionError.invalidAmount
        }
        try await transactionRepository.updateTransaction(transaction)
        // Update reminder after editing.
        notificationService.cancelReminder(forTransactionId: transaction.id)
        notificationService.scheduleReminder(for: transaction)
    }

    /// Persists a transaction update without touching notification scheduling.
    /// Useful for UI-only changes like toggling subtasks completion.
    func updateTransactionPersistOnly(_ transaction: Transaction) async throws {
        // Keep the same guard to avoid persisting invalid transaction states.
        // (The app already relies on `amount > 0` for created/updated transactions.)
        guard transaction.amount > 0 else {
            throw TransactionError.invalidAmount
        }
        try await transactionRepository.updateTransaction(transaction)
    }
    
    func deleteTransaction(id: String) async throws {
        notificationService.cancelReminder(forTransactionId: id)
        try await transactionRepository.deleteTransaction(id: id)
    }
    
    func getTransactions(by category: Category) async throws -> [Transaction] {
        return try await transactionRepository.getTransactions(by: category)
    }
    
    func getTransactions(from startDate: Date, to endDate: Date) async throws -> [Transaction] {
        return try await transactionRepository.getTransactions(from: startDate, to: endDate)
    }
}

enum TransactionError: LocalizedError {
    case invalidAmount
    case transactionNotFound
    
    var errorDescription: String? {
        switch self {
        case .invalidAmount:
            return "Transaction amount must be greater than 0"
        case .transactionNotFound:
            return "Transaction not found"
        }
    }
}
