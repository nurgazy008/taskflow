//
//  TransactionUseCase.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

class TransactionUseCase {
    private let transactionRepository: TransactionRepository
    
    init(transactionRepository: TransactionRepository) {
        self.transactionRepository = transactionRepository
    }
    
    func getAllTransactions() async throws -> [Transaction] {
        return try await transactionRepository.getAllTransactions()
    }
    
    func createTransaction(_ transaction: Transaction) async throws {
        guard transaction.amount > 0 else {
            throw TransactionError.invalidAmount
        }
        try await transactionRepository.createTransaction(transaction)
    }
    
    func updateTransaction(_ transaction: Transaction) async throws {
        guard transaction.amount > 0 else {
            throw TransactionError.invalidAmount
        }
        try await transactionRepository.updateTransaction(transaction)
    }
    
    func deleteTransaction(id: String) async throws {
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
