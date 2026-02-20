//
//  ContentView.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var authViewModel: AuthViewModel
    
    var body: some View {
        Group {
            if authViewModel.isAuthenticated {
                MainTabView(authViewModel: authViewModel)
            } else {
                LoginView(viewModel: authViewModel)
            }
        }
        .onChange(of: authViewModel.isAuthenticated) { _, newValue in
            // Handle authentication state changes
        }
    }
}

struct MainTabView: View {
    @ObservedObject var authViewModel: AuthViewModel
    @State private var isAuthenticated: Bool
    
    init(authViewModel: AuthViewModel) {
        self.authViewModel = authViewModel
        _isAuthenticated = State(initialValue: authViewModel.isAuthenticated)
    }
    
    var body: some View {
        TabView {
            DashboardView(viewModel: DashboardViewModel(
                analyticsUseCase: AppContainer.shared.analyticsUseCase,
                transactionUseCase: AppContainer.shared.transactionUseCase
            ))
            .tabItem {
                Label("Dashboard", systemImage: "house.fill")
            }
            
            TransactionsView(viewModel: TransactionsViewModel(
                transactionUseCase: AppContainer.shared.transactionUseCase
            ))
            .tabItem {
                Label("Transactions", systemImage: "list.bullet")
            }
            
            AnalyticsView(viewModel: AnalyticsViewModel(
                analyticsUseCase: AppContainer.shared.analyticsUseCase
            ))
            .tabItem {
                Label("Analytics", systemImage: "chart.bar.fill")
            }
            
            ProfileView(
                viewModel: ProfileViewModel(authUseCase: AppContainer.shared.authUseCase),
                isAuthenticated: $isAuthenticated
            )
            .tabItem {
                Label("Profile", systemImage: "person.fill")
            }
        }
        .onChange(of: authViewModel.isAuthenticated) { _, newValue in
            isAuthenticated = newValue
        }
    }
}

#Preview {
    ContentView(authViewModel: AuthViewModel(authUseCase: AppContainer.shared.authUseCase))
}
