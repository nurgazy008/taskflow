//
//  AuthRepositoryImpl.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

class AuthRepositoryImpl: AuthRepository {
    private let storageService: StorageService
    
    init(storageService: StorageService) {
        self.storageService = storageService
    }
    
    func login(email: String, password: String) async throws -> User {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Mock authentication - in real app, this would call backend API
        let users = storageService.getUsers()
        if let user = users.first(where: { $0.email == email }) {
            storageService.setCurrentUser(user)
            return user
        }
        
        throw AuthError.userNotFound
    }
    
    func register(email: String, password: String, name: String) async throws -> User {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Mock registration - in real app, this would call backend API
        let user = User(email: email, name: name)
        storageService.saveUser(user)
        storageService.setCurrentUser(user)
        return user
    }
    
    func logout() async throws {
        // Simulate network delay
        try await Task.sleep(nanoseconds: 300_000_000)
        storageService.clearCurrentUser()
    }
    
    func getCurrentUser() -> User? {
        return storageService.getCurrentUser()
    }
    
    func isAuthenticated() -> Bool {
        return storageService.getCurrentUser() != nil
    }
}
