//
//  TransactionsView.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import SwiftUI

struct TransactionsView: View {
    @StateObject private var viewModel: TransactionsViewModel
    @State private var showCalendar = false
    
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
                    if showCalendar {
                        CalendarTransactionsView(viewModel: viewModel)
                    } else {
                        if groupedTransactions.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 42))
                                    .foregroundColor(.secondary)
                                Text("No matching transactions")
                                    .font(.headline)
                                Text("Try another search query or priority")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            List {
                                // Optional horizontal filter chips for priority.
                                if !TransactionPriority.allCases.isEmpty {
                                    Section {
                                        ScrollView(.horizontal, showsIndicators: false) {
                                            HStack(spacing: 8) {
                                                Button {
                                                    viewModel.selectedPriority = nil
                                                } label: {
                                                    Text("All")
                                                        .padding(.horizontal, 12)
                                                        .padding(.vertical, 6)
                                                        .background(
                                                            Capsule()
                                                                .fill(viewModel.selectedPriority == nil
                                                                      ? Color.accentColor.opacity(0.15)
                                                                      : Color(.secondarySystemBackground))
                                                        )
                                                }
                                                
                                                ForEach(TransactionPriority.allCases) { priority in
                                                    Button {
                                                        viewModel.selectedPriority = priority
                                                    } label: {
                                                        Text(priority.displayName.capitalized)
                                                            .padding(.horizontal, 12)
                                                            .padding(.vertical, 6)
                                                            .background(
                                                                Capsule()
                                                                    .fill(viewModel.selectedPriority == priority
                                                                          ? Color.accentColor.opacity(0.15)
                                                                          : Color(.secondarySystemBackground))
                                                            )
                                                    }
                                                }
                                            }
                                            .padding(.vertical, 4)
                                        }
                                    }
                                }
                                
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
                                            guard let transactions = groupedTransactions[date] else { return }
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
            }
            .navigationTitle("Transactions")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if viewModel.hasActiveFilters {
                        Button("Clear") {
                            viewModel.clearFilters()
                        }
                    }
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button {
                        showCalendar.toggle()
                    } label: {
                        Image(systemName: showCalendar ? "list.bullet" : "calendar")
                    }
                    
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
            /// Native search bar in the navigation area.
            /// Search text is handled by the ViewModel.
            .searchable(
                text: $viewModel.searchText,
                placement: .navigationBarDrawer(displayMode: .automatic),
                prompt: "Search by description or category"
            )
        }
    }
    
    private var groupedTransactions: [Date: [Transaction]] {
        let calendar = Calendar.current
        // Group already‑filtered transactions to keep search logic centralized.
        return Dictionary(grouping: viewModel.filteredTransactions) { transaction in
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
