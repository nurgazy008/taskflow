//
//  DashboardViewModel.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation
import SwiftUI

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var summary: FinancialSummary?
    @Published var recentTransactions: [Transaction] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let analyticsUseCase: AnalyticsUseCase
    private let transactionUseCase: TransactionUseCase
    
    init(analyticsUseCase: AnalyticsUseCase, transactionUseCase: TransactionUseCase) {
        self.analyticsUseCase = analyticsUseCase
        self.transactionUseCase = transactionUseCase
    }
    
    func loadData() async {
        isLoading = true
        errorMessage = nil
        
        do {
            async let summaryTask = analyticsUseCase.getFinancialSummary()
            async let transactionsTask = transactionUseCase.getAllTransactions()
            
            summary = try await summaryTask
            let allTransactions = try await transactionsTask
            recentTransactions = Array(allTransactions.sorted { $0.date > $1.date }.prefix(5))
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
