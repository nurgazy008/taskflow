//
//  AnalyticsViewModel.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation
import SwiftUI

@MainActor
class AnalyticsViewModel: ObservableObject {
    @Published var summary: FinancialSummary?
    @Published var categorySpending: [CategorySpending] = []
    @Published var monthlySummary: [String: FinancialSummary] = [:]
    @Published var dailyTrend: [DailyTrendPoint] = []
    @Published var weeklyTrend: [WeeklyTrendPoint] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let analyticsUseCase: AnalyticsUseCase
    
    init(analyticsUseCase: AnalyticsUseCase) {
        self.analyticsUseCase = analyticsUseCase
    }
    
    func loadData() async {
        isLoading = true
        errorMessage = nil
        
        do {
            async let summaryTask = analyticsUseCase.getFinancialSummary()
            async let categoryTask = analyticsUseCase.getCategorySpending()
            async let monthlyTask = analyticsUseCase.getMonthlySummary()
            async let dailyTask = analyticsUseCase.getDailyTrend(lastNDays: 7)
            async let weeklyTask = analyticsUseCase.getWeeklyTrend(lastNWeeks: 4)
            
            summary = try await summaryTask
            categorySpending = try await categoryTask
            monthlySummary = try await monthlyTask
            dailyTrend = try await dailyTask
            weeklyTrend = try await weeklyTask
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
