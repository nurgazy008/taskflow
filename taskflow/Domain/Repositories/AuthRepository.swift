//
//  AuthRepository.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

protocol AuthRepository {
    func login(email: String, password: String) async throws -> User
    func register(email: String, password: String, name: String) async throws -> User
    func logout() async throws
    func getCurrentUser() -> User?
    func isAuthenticated() -> Bool
}
