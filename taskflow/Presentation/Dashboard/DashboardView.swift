//
//  DashboardView.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel: DashboardViewModel
    
    init(viewModel: DashboardViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .padding(.top, 100)
                    } else if let summary = viewModel.summary {
                        // Balance Card
                        VStack(spacing: 12) {
                            Text("Total Balance")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            Text(formatCurrency(summary.balance))
                                .font(.system(size: 40, weight: .bold))
                                .foregroundColor(summary.balance >= 0 ? .green : .red)
                            
                            HStack(spacing: 40) {
                                VStack {
                                    Text("Income")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(formatCurrency(summary.totalIncome))
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.green)
                                }
                                
                                VStack {
                                    Text("Expenses")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Text(formatCurrency(summary.totalExpenses))
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.red)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(16)
                        
                        // Recent Transactions
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recent Transactions")
                                .font(.headline)
                            
                            if viewModel.recentTransactions.isEmpty {
                                Text("No transactions yet")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity, alignment: .center)
                                    .padding()
                            } else {
                                ForEach(viewModel.recentTransactions) { transaction in
                                    TransactionRowView(transaction: transaction)
                                }
                            }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(16)
                    }
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .task {
                await viewModel.loadData()
            }
            .refreshable {
                await viewModel.loadData()
            }
        }
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: amount)) ?? "$0.00"
    }
}

struct TransactionRowView: View {
    let transaction: Transaction
    
    /// Maps transaction priority to a color that works in Light & Dark Mode.
    private var priorityColor: Color {
        switch transaction.priority {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }
    
    var body: some View {
        HStack {
            Image(systemName: transaction.category.icon)
                .foregroundColor(Color(transaction.category.color))
                .frame(width: 40, height: 40)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.category.name)
                    .font(.headline)
                
                Text(transaction.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatAmount(transaction.amount))
                    .font(.headline)
                    .foregroundColor(transaction.type == .income ? .green : .red)
                
                Text(formatDate(transaction.date))
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                // Small pill to indicate transaction priority.
                Text(transaction.priority.displayName.capitalized)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(priorityColor.opacity(0.15))
                    )
                    .foregroundColor(priorityColor)
            }
        }
        .padding(.vertical, 8)
    }
    
    private func formatAmount(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: amount)) ?? "$0.00"
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

#Preview {
    DashboardView(viewModel: DashboardViewModel(
        analyticsUseCase: AnalyticsUseCase(transactionRepository: TransactionRepositoryImpl(storageService: StorageService.shared)),
        transactionUseCase: TransactionUseCase(transactionRepository: TransactionRepositoryImpl(storageService: StorageService.shared))
    ))
}
