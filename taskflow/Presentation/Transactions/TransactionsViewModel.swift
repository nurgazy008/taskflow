//
//  TransactionsViewModel.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation
import SwiftUI

@MainActor
class TransactionsViewModel: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedTransaction: Transaction?
    @Published var showAddTransaction = false
    
    private let transactionUseCase: TransactionUseCase
    
    init(transactionUseCase: TransactionUseCase) {
        self.transactionUseCase = transactionUseCase
    }
    
    func loadTransactions() async {
        isLoading = true
        errorMessage = nil
        
        do {
            transactions = try await transactionUseCase.getAllTransactions()
            transactions.sort { $0.date > $1.date }
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func deleteTransaction(_ transaction: Transaction) async {
        do {
            try await transactionUseCase.deleteTransaction(id: transaction.id)
            await loadTransactions()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func createTransaction(_ transaction: Transaction) async throws {
        try await transactionUseCase.createTransaction(transaction)
        await loadTransactions()
    }
    
    func updateTransaction(_ transaction: Transaction) async throws {
        try await transactionUseCase.updateTransaction(transaction)
        await loadTransactions()
    }
}
