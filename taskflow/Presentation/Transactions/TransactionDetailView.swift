//
//  TransactionDetailView.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import SwiftUI

struct TransactionDetailView: View {
    let transaction: Transaction
    @ObservedObject var viewModel: TransactionsViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var showEditSheet = false
    
    var body: some View {
        List {
            Section {
                HStack {
                    Image(systemName: transaction.category.icon)
                        .foregroundColor(Color(transaction.category.color))
                        .frame(width: 50, height: 50)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(transaction.category.name)
                            .font(.headline)
                        Text(transaction.description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        // Priority label under the description.
                        Text("Priority: \(transaction.priority.displayName.capitalized)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(formatAmount(transaction.amount))
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(transaction.type == .income ? .green : .red)
                }
                .padding(.vertical, 8)
            }
            
            Section("Details") {
                HStack {
                    Text("Type")
                    Spacer()
                    Text(transaction.type.rawValue)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Date")
                    Spacer()
                    Text(formatDate(transaction.date))
                        .foregroundColor(.secondary)
                }
            }
            
            Section {
                Button(role: .destructive) {
                    Task {
                        await viewModel.deleteTransaction(transaction)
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
            EditTransactionView(transaction: transaction, viewModel: viewModel)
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
