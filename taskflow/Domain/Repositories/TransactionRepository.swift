//
//  TransactionRepository.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

protocol TransactionRepository {
    func getAllTransactions() async throws -> [Transaction]
    func getTransaction(by id: String) async throws -> Transaction?
    func createTransaction(_ transaction: Transaction) async throws
    func updateTransaction(_ transaction: Transaction) async throws
    func deleteTransaction(id: String) async throws
    func getTransactions(by category: Category) async throws -> [Transaction]
    func getTransactions(from startDate: Date, to endDate: Date) async throws -> [Transaction]
}
