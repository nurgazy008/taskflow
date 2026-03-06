//
//  CloudSyncService.swift
//  taskflow
//
//  Simple iCloud key‑value sync for transactions using
//  NSUbiquitousKeyValueStore. This is a lightweight way
//  to keep data in sync across the user’s devices.
//

import Foundation

final class CloudSyncService {
    static let shared = CloudSyncService()
    
    private let store = NSUbiquitousKeyValueStore.default
    private let transactionsKey = "transactions_cloud"
    
    private init() {}
    
    /// Uploads the current list of transactions to iCloud KVS.
    func syncTransactionsToCloud(_ transactions: [Transaction]) {
        do {
            let data = try JSONEncoder().encode(transactions)
            store.set(data, forKey: transactionsKey)
            store.synchronize()
        } catch {
            print("Cloud sync encode error: \(error.localizedDescription)")
        }
    }
    
    /// Loads transactions from iCloud KVS, if available.
    func loadTransactionsFromCloud() -> [Transaction] {
        guard let data = store.data(forKey: transactionsKey) else {
            return []
        }
        do {
            let transactions = try JSONDecoder().decode([Transaction].self, from: data)
            return transactions
        } catch {
            print("Cloud sync decode error: \(error.localizedDescription)")
            return []
        }
    }
}

