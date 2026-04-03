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
    
    /// True when search or at least one filter is applied.
    var hasActiveFilters: Bool {
        !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || selectedPriority != nil
    }
    
    /// Reset all search/filter state to default values.
    func clearFilters() {
        searchText = ""
        selectedPriority = nil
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

    /// Updates a single subtask completion state and persists it.
    /// This path avoids notification scheduling/cancellation so subtask toggles stay "UI-only".
    func updateSubtaskCompletion(
        transactionId: String,
        subtaskId: String,
        isCompleted: Bool
    ) async {
        guard let transactionIndex = transactions.firstIndex(where: { $0.id == transactionId }) else {
            return
        }
        guard let subtaskIndex = transactions[transactionIndex].subtasks.firstIndex(where: { $0.id == subtaskId }) else {
            return
        }
        
        var updatedTransaction = transactions[transactionIndex]
        updatedTransaction.subtasks[subtaskIndex].isCompleted = isCompleted

        // Update local in-memory state first for snappy UI.
        transactions[transactionIndex] = updatedTransaction
        errorMessage = nil
        
        do {
            try await transactionUseCase.updateTransactionPersistOnly(updatedTransaction)
            await loadTransactions()
        } catch {
            self.errorMessage = error.localizedDescription
            // Roll back local state if persistence failed.
            // (We do a full reload below anyway, but this keeps state correct during the failure window.)
            await loadTransactions()
        }
    }
}
