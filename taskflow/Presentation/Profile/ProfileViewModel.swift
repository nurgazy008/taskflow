//
//  ProfileViewModel.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation
import SwiftUI

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let authUseCase: AuthUseCase
    
    init(authUseCase: AuthUseCase) {
        self.authUseCase = authUseCase
        loadUser()
    }
    
    func loadUser() {
        currentUser = authUseCase.getCurrentUser()
    }
    
    func logout() async {
        isLoading = true
        errorMessage = nil
        
        do {
            try await authUseCase.logout()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
