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
    /// All transactions loaded from the use case / repository.
    @Published var transactions: [Transaction] = []
    
    /// Bound to the SwiftUI `.searchable` modifier in the view.
    @Published var searchText: String = ""
    
    /// Optional: filter by priority (nil means show all).
    @Published var selectedPriority: TransactionPriority? = nil
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedTransaction: Transaction?
    @Published var showAddTransaction = false
    
    private let transactionUseCase: TransactionUseCase
    
    init(transactionUseCase: TransactionUseCase) {
        self.transactionUseCase = transactionUseCase
    }
    
    // MARK: - Derived data for the View
    
    /// Transactions filtered by search text and optional priority.
    /// Keeping this logic in the ViewModel helps the view stay simple.
    var filteredTransactions: [Transaction] {
        transactions.filter { transaction in
            // Filter by search text (matches description or category name).
            let matchesSearch: Bool
            if searchText.isEmpty {
                matchesSearch = true
            } else {
                let text = searchText.lowercased()
                matchesSearch =
                transaction.description.lowercased().contains(text) ||
                transaction.category.name.lowercased().contains(text)
            }
            
            // Filter by priority if user selected one.
            let matchesPriority: Bool
            if let selectedPriority {
                matchesPriority = transaction.priority == selectedPriority
            } else {
                matchesPriority = true
            }
            
            return matchesSearch && matchesPriority
        }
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
