//
//  TransactionDetailView.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import SwiftUI

struct TransactionDetailView: View {
    @ObservedObject var viewModel: TransactionsViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var showEditSheet = false
    @State private var currentTransaction: Transaction

    init(transaction: Transaction, viewModel: TransactionsViewModel) {
        self.viewModel = viewModel
        _currentTransaction = State(initialValue: transaction)
    }
    
    var body: some View {
        List {
            Section {
                HStack {
                    Image(systemName: currentTransaction.category.icon)
                        .foregroundColor(Color(currentTransaction.category.color))
                        .frame(width: 50, height: 50)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(currentTransaction.category.name)
                            .font(.headline)
                        Text(currentTransaction.description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        // Priority label under the description.
                        Text("Priority: \(currentTransaction.priority.displayName.capitalized)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(formatAmount(currentTransaction.amount))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(currentTransaction.type == .income ? .green : .red)
                }
                .padding(.vertical, 8)
            }
            
            Section("Details") {
                HStack {
                    Text("Type")
                    Spacer()
                    Text(currentTransaction.type.rawValue)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Date")
                    Spacer()
                    Text(formatDate(currentTransaction.date))
                        .foregroundColor(.secondary)
                }
            }

            Section("Subtasks") {
                let completed = currentTransaction.completedSubtasksCount
                let total = currentTransaction.totalSubtasksCount
                if total == 0 {
                    Text("0/0")
                        .foregroundColor(.secondary)
                } else {
                    Text("\(completed)/\(total)")
                        .font(.headline)
                }
                
                if currentTransaction.subtasks.isEmpty {
                    Text("No subtasks yet")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(currentTransaction.subtasks) { subtask in
                        Button {
                            let newValue = !subtask.isCompleted
                            if let idx = currentTransaction.subtasks.firstIndex(where: { $0.id == subtask.id }) {
                                currentTransaction.subtasks[idx].isCompleted = newValue
                            }
                            Task {
                                await viewModel.updateSubtaskCompletion(
                                    transactionId: currentTransaction.id,
                                    subtaskId: subtask.id,
                                    isCompleted: newValue
                                )
                            }
                        } label: {
                            HStack {
                                Image(systemName: subtask.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(subtask.isCompleted ? .green : .secondary)
                                Text(subtask.title)
                                    .foregroundColor(.primary)
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            
            Section {
                Button(role: .destructive) {
                    Task {
                        await viewModel.deleteTransaction(currentTransaction)
                        dismiss()
                    }
                } label: {
                    HStack {
                        Spacer()
                        Text("Delete Transaction")
                        Spacer()
                    }
                }
            }
        }
        .navigationTitle("Transaction")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showEditSheet = true
                } label: {
                    Text("Edit")
                }
            }
        }
        .sheet(isPresented: $showEditSheet) {
            EditTransactionView(transaction: currentTransaction, viewModel: viewModel)
        }
        .onChange(of: showEditSheet) { _, isPresented in
            guard isPresented == false else { return }
            // Ensure the detail screen reflects any edits saved in the sheet.
            if let updated = viewModel.transactions.first(where: { $0.id == currentTransaction.id }) {
                currentTransaction = updated
            }
        }
    }
    
    private func formatAmount(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: amount)) ?? "$0.00"
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

#Preview {
    NavigationStack {
        TransactionDetailView(
            transaction: Transaction(
                amount: 100,
                category: Category.defaultCategories[0],
                description: "Test",
                date: Date(),
                type: .expense
            ),
            viewModel: TransactionsViewModel(transactionUseCase: TransactionUseCase(transactionRepository: TransactionRepositoryImpl(storageService: StorageService.shared)))
        )
    }
}
