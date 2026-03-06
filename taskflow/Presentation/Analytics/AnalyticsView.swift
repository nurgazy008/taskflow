//
//  AnalyticsView.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import SwiftUI

struct AnalyticsView: View {
    @StateObject private var viewModel: AnalyticsViewModel
    
    init(viewModel: AnalyticsViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(.top, 100)
                    } else {
                        // Summary Cards
                        if let summary = viewModel.summary {
                            VStack(spacing: 16) {
                                SummaryCard(title: "Total Income", amount: summary.totalIncome, color: .green)
                                SummaryCard(title: "Total Expenses", amount: summary.totalExpenses, color: .red)
                                SummaryCard(title: "Balance", amount: summary.balance, color: summary.balance >= 0 ? .green : .red)
                            }
                        }
                        
                        // Category Spending
                        if !viewModel.categorySpending.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Spending by Category")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                VStack(spacing: 12) {
                                    ForEach(viewModel.categorySpending.prefix(5), id: \.category.id) { spending in
                                        CategorySpendingRow(spending: spending)
                                    }
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(16)
                                .padding(.horizontal)
                            }
                        }
                        
                        // Monthly Chart
                        if !viewModel.monthlySummary.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Monthly Overview")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                MonthlyChartView(monthlySummary: viewModel.monthlySummary)
                                    .frame(height: 200)
                                    .padding()
                                    .background(Color(.systemGray6))
                                    .cornerRadius(16)
                                    .padding(.horizontal)
                            }
                        }
                        
                        // Daily Trend
                        if !viewModel.dailyTrend.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Daily Trend (last 7 days)")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                VStack(spacing: 8) {
                                    ForEach(viewModel.dailyTrend, id: \.date) { point in
                                        HStack {
                                            Text(formatDay(point.date))
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            
                                            Spacer()
                                            
                                            Text(formatCurrency(point.balance))
                                                .font(.subheadline)
                                                .foregroundColor(point.balance >= 0 ? .green : .red)
                                        }
                                    }
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(16)
                                .padding(.horizontal)
                            }
                        }
                        
                        // Weekly Trend
                        if !viewModel.weeklyTrend.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Weekly Trend (last 4 weeks)")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                VStack(spacing: 8) {
                                    ForEach(Array(viewModel.weeklyTrend.enumerated()), id: \.offset) { _, point in
                                        HStack {
                                            Text("Week \(point.weekOfYear), \(point.year)")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            
                                            Spacer()
                                            
                                            Text(formatCurrency(point.balance))
                                                .font(.subheadline)
                                                .foregroundColor(point.balance >= 0 ? .green : .red)
                                        }
                                    }
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(16)
                                .padding(.horizontal)
                            }
                        }
                        
                        if viewModel.categorySpending.isEmpty && viewModel.monthlySummary.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "chart.bar")
                                    .font(.system(size: 60))
                                    .foregroundColor(.secondary)
                                Text("No data available")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                Text("Add transactions to see analytics")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 100)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Analytics")
            .task {
                await viewModel.loadData()
            }
            .refreshable {
                await viewModel.loadData()
            }
        }
    }
}

struct SummaryCard: View {
    let title: String
    let amount: Double
    let color: Color
    
    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(formatCurrency(amount))
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding(.horizontal)
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: amount)) ?? "$0.00"
    }
}

struct CategorySpendingRow: View {
    let spending: CategorySpending
    
    var body: some View {
        HStack {
            Image(systemName: spending.category.icon)
                .foregroundColor(Color(spending.category.color))
                .frame(width: 30, height: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(spending.category.name)
                    .font(.headline)
                
                Text(String(format: "%.1f%%", spending.percentage))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(formatCurrency(spending.amount))
                .font(.headline)
        }
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: amount)) ?? "$0.00"
    }
}

struct MonthlyChartView: View {
    let monthlySummary: [String: FinancialSummary]
    
    var body: some View {
        VStack(spacing: 16) {
            ForEach(sortedMonths.prefix(6), id: \.key) { month in
                VStack(alignment: .leading, spacing: 8) {
                    Text(month.key)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 16) {
                        // Income
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Circle()
                                    .fill(Color.green)
                                    .frame(width: 8, height: 8)
                                Text("Income")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Text(formatCurrency(month.value.totalIncome))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                        }
                        
                        Spacer()
                        
                        // Expenses
                        VStack(alignment: .trailing, spacing: 4) {
                            HStack {
                                Text("Expenses")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 8, height: 8)
                            }
                            Text(formatCurrency(month.value.totalExpenses))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Balance
                    HStack {
                        Text("Balance:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text(formatCurrency(month.value.balance))
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(month.value.balance >= 0 ? .green : .red)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            }
        }
    }
    
    private var sortedMonths: [(key: String, value: FinancialSummary)] {
        monthlySummary.sorted { $0.key < $1.key }
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$0"
    }
}

// MARK: - Helpers

private func formatDay(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    return formatter.string(from: date)
}

private func formatCurrency(_ amount: Double) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencyCode = "USD"
    return formatter.string(from: NSNumber(value: amount)) ?? "$0.00"
}

#Preview {
    AnalyticsView(viewModel: AnalyticsViewModel(analyticsUseCase: AnalyticsUseCase(transactionRepository: TransactionRepositoryImpl(storageService: StorageService.shared))))
}
