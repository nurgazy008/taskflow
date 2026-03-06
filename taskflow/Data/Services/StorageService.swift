//
//  StorageService.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

class StorageService {
    static let shared = StorageService()
    
    private let userDefaults = UserDefaults.standard
    private let currentUserKey = "currentUser"
    private let usersKey = "users"
    private let transactionsKey = "transactions"
    private let cloudSyncService = CloudSyncService.shared
    
    private init() {}
    
    // MARK: - User Management
    
    func saveUser(_ user: User) {
        var users = getUsers()
        if let index = users.firstIndex(where: { $0.id == user.id }) {
            users[index] = user
        } else {
            users.append(user)
        }
        saveUsers(users)
    }
    
    func getUsers() -> [User] {
        guard let data = userDefaults.data(forKey: usersKey),
              let users = try? JSONDecoder().decode([User].self, from: data) else {
            return []
        }
        return users
    }
    
    private func saveUsers(_ users: [User]) {
        if let data = try? JSONEncoder().encode(users) {
            userDefaults.set(data, forKey: usersKey)
        }
    }
    
    func setCurrentUser(_ user: User) {
        if let data = try? JSONEncoder().encode(user) {
            userDefaults.set(data, forKey: currentUserKey)
        }
    }
    
    func getCurrentUser() -> User? {
        guard let data = userDefaults.data(forKey: currentUserKey),
              let user = try? JSONDecoder().decode(User.self, from: data) else {
            return nil
        }
        return user
    }
    
    func clearCurrentUser() {
        userDefaults.removeObject(forKey: currentUserKey)
    }
    
    // MARK: - Transaction Management
    
    func saveTransaction(_ transaction: Transaction) {
        var transactions = getTransactions()
        transactions.append(transaction)
        saveTransactions(transactions)
    }
    
    func updateTransaction(_ transaction: Transaction) {
        var transactions = getTransactions()
        if let index = transactions.firstIndex(where: { $0.id == transaction.id }) {
            transactions[index] = transaction
            saveTransactions(transactions)
        }
    }
    
    func deleteTransaction(id: String) {
        var transactions = getTransactions()
        transactions.removeAll { $0.id == id }
        saveTransactions(transactions)
    }
    
    func getTransactions() -> [Transaction] {
        guard let data = userDefaults.data(forKey: transactionsKey),
              let transactions = try? JSONDecoder().decode([Transaction].self, from: data) else {
            return []
        }
        return transactions
    }
    
    private func saveTransactions(_ transactions: [Transaction]) {
        if let data = try? JSONEncoder().encode(transactions) {
            userDefaults.set(data, forKey: transactionsKey)
        }
        // Mirror local changes to iCloud key‑value storage.
        cloudSyncService.syncTransactionsToCloud(transactions)
    }
}
