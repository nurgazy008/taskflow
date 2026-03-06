//
//  CalendarTransactionsView.swift
//  taskflow
//
//  Simple day/week calendar‑style view for transactions.
//

import SwiftUI

struct CalendarTransactionsView: View {
    @ObservedObject var viewModel: TransactionsViewModel
    
    enum CalendarGrouping: String, CaseIterable, Identifiable {
        case day
        case week
        
        var id: String { rawValue }
        
        var title: String {
            switch self {
            case .day: return "Day"
            case .week: return "Week"
            }
        }
    }
    
    @State private var grouping: CalendarGrouping = .day
    
    var body: some View {
        List {
            Section {
                Picker("Grouping", selection: $grouping) {
                    ForEach(CalendarGrouping.allCases) { mode in
                        Text(mode.title).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
            }
            
            ForEach(sortedKeys, id: \.self) { key in
                if let summary = groupedSummaries[key] {
                    Section(header: Text(key)) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Income")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(formatCurrency(summary.income))
                                    .font(.subheadline)
                                    .foregroundColor(.green)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Expenses")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(formatCurrency(summary.expenses))
                                    .font(.subheadline)
                                    .foregroundColor(.red)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
    }
    
    private struct PeriodSummary {
        let income: Double
        let expenses: Double
    }
    
    private var groupedSummaries: [String: PeriodSummary] {
        let calendar = Calendar.current
        let transactions = viewModel.filteredTransactions
        
        switch grouping {
        case .day:
            var result: [String: PeriodSummary] = [:]
            for t in transactions {
                let day = calendar.startOfDay(for: t.date)
                let key = formatDay(day)
                let current = result[key] ?? PeriodSummary(income: 0, expenses: 0)
                if t.type == .income {
                    result[key] = PeriodSummary(income: current.income + t.amount, expenses: current.expenses)
                } else {
                    result[key] = PeriodSummary(income: current.income, expenses: current.expenses + t.amount)
                }
            }
            return result
        case .week:
            var result: [String: PeriodSummary] = [:]
            for t in transactions {
                let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: t.date)
                let weekOfYear = components.weekOfYear ?? 0
                let year = components.yearForWeekOfYear ?? 0
                let key = "Week \(weekOfYear), \(year)"
                let current = result[key] ?? PeriodSummary(income: 0, expenses: 0)
                if t.type == .income {
                    result[key] = PeriodSummary(income: current.income + t.amount, expenses: current.expenses)
                } else {
                    result[key] = PeriodSummary(income: current.income, expenses: current.expenses + t.amount)
                }
            }
            return result
        }
    }
    
    private var sortedKeys: [String] {
        groupedSummaries.keys.sorted()
    }
    
    private func formatDay(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$0"
    }
}

