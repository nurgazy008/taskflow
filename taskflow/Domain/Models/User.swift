//
//  User.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

struct User: Identifiable, Codable {
    let id: String
    var email: String
    var name: String
    var createdAt: Date
    
    init(id: String = UUID().uuidString, email: String, name: String, createdAt: Date = Date()) {
        self.id = id
        self.email = email
        self.name = name
        self.createdAt = createdAt
    }
}
