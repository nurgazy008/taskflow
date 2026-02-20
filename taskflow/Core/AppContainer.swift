//
//  AppContainer.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

class AppContainer {
    static let shared = AppContainer()
    
    // Services
    let storageService: StorageService
    
    // Repositories
    let authRepository: AuthRepository
    let transactionRepository: TransactionRepository
    
    // Use Cases
    let authUseCase: AuthUseCase
    let transactionUseCase: TransactionUseCase
    let analyticsUseCase: AnalyticsUseCase
    
    private init() {
        // Initialize services
        storageService = StorageService.shared
        
        // Initialize repositories
        authRepository = AuthRepositoryImpl(storageService: storageService)
        transactionRepository = TransactionRepositoryImpl(storageService: storageService)
        
        // Initialize use cases
        authUseCase = AuthUseCase(authRepository: authRepository)
        transactionUseCase = TransactionUseCase(transactionRepository: transactionRepository)
        analyticsUseCase = AnalyticsUseCase(transactionRepository: transactionRepository)
    }
}
