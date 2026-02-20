//
//  TransactionsView.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import SwiftUI

struct TransactionsView: View {
    @StateObject private var viewModel: TransactionsViewModel
    
    init(viewModel: TransactionsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.transactions.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "list.bullet.rectangle")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        Text("No transactions yet")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Tap + to add your first transaction")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(groupedTransactions.keys.sorted(by: >), id: \.self) { date in
                            Section(header: Text(formatSectionDate(date))) {
                                ForEach(groupedTransactions[date] ?? []) { transaction in
                                    NavigationLink {
                                        TransactionDetailView(transaction: transaction, viewModel: viewModel)
                                    } label: {
                                        TransactionRowView(transaction: transaction)
                                    }
                                }
                                .onDelete { indexSet in
                                    if let date = groupedTransactions.keys.sorted(by: >).first(where: { groupedTransactions[$0] != nil }),
                                       let transactions = groupedTransactions[date] {
                                        for index in indexSet {
                                            Task {
                                                await viewModel.deleteTransaction(transactions[index])
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Transactions")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showAddTransaction = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddTransaction) {
                AddTransactionView(viewModel: viewModel)
            }
            .task {
                await viewModel.loadTransactions()
            }
            .refreshable {
                await viewModel.loadTransactions()
            }
        }
    }
    
    private var groupedTransactions: [Date: [Transaction]] {
        let calendar = Calendar.current
        return Dictionary(grouping: viewModel.transactions) { transaction in
            calendar.startOfDay(for: transaction.date)
        }
    }
    
    private func formatSectionDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

#Preview {
    TransactionsView(viewModel: TransactionsViewModel(transactionUseCase: TransactionUseCase(transactionRepository: TransactionRepositoryImpl(storageService: StorageService.shared))))
}
