//
//  AuthUseCase.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

class AuthUseCase {
    private let authRepository: AuthRepository
    
    init(authRepository: AuthRepository) {
        self.authRepository = authRepository
    }
    
    func login(email: String, password: String) async throws -> User {
        guard !email.isEmpty, !password.isEmpty else {
            throw AuthError.invalidCredentials
        }
        return try await authRepository.login(email: email, password: password)
    }
    
    func register(email: String, password: String, name: String) async throws -> User {
        guard !email.isEmpty, !password.isEmpty, !name.isEmpty else {
            throw AuthError.invalidCredentials
        }
        guard password.count >= 6 else {
            throw AuthError.weakPassword
        }
        return try await authRepository.register(email: email, password: password, name: name)
    }
    
    func logout() async throws {
        try await authRepository.logout()
    }
    
    func getCurrentUser() -> User? {
        return authRepository.getCurrentUser()
    }
    
    func isAuthenticated() -> Bool {
        return authRepository.isAuthenticated()
    }
}

enum AuthError: LocalizedError {
    case invalidCredentials
    case weakPassword
    case userNotFound
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Invalid email or password"
        case .weakPassword:
            return "Password must be at least 6 characters"
        case .userNotFound:
            return "User not found"
        }
    }
}
