//
//  TransactionRepositoryImpl.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

class TransactionRepositoryImpl: TransactionRepository {
    private let storageService: StorageService
    
    init(storageService: StorageService) {
        self.storageService = storageService
    }
    
    func getAllTransactions() async throws -> [Transaction] {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 300_000_000)
        return storageService.getTransactions()
    }
    
    func getTransaction(by id: String) async throws -> Transaction? {
        try await Task.sleep(nanoseconds: 200_000_000)
        return storageService.getTransactions().first { $0.id == id }
    }
    
    func createTransaction(_ transaction: Transaction) async throws {
        try await Task.sleep(nanoseconds: 300_000_000)
        storageService.saveTransaction(transaction)
    }
    
    func updateTransaction(_ transaction: Transaction) async throws {
        try await Task.sleep(nanoseconds: 300_000_000)
        storageService.updateTransaction(transaction)
    }
    
    func deleteTransaction(id: String) async throws {
        try await Task.sleep(nanoseconds: 300_000_000)
        storageService.deleteTransaction(id: id)
    }
    
    func getTransactions(by category: Category) async throws -> [Transaction] {
        try await Task.sleep(nanoseconds: 200_000_000)
        return storageService.getTransactions().filter { $0.category.id == category.id }
    }
    
    func getTransactions(from startDate: Date, to endDate: Date) async throws -> [Transaction] {
        try await Task.sleep(nanoseconds: 200_000_000)
        return storageService.getTransactions().filter { transaction in
            transaction.date >= startDate && transaction.date <= endDate
        }
    }
}
