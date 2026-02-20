//
//  Category.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import Foundation

struct Category: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var icon: String
    var color: String
    
    init(id: String = UUID().uuidString, name: String, icon: String, color: String) {
        self.id = id
        self.name = name
        self.icon = icon
        self.color = color
    }
}

extension Category {
    static let defaultCategories: [Category] = [
        Category(name: "Food", icon: "fork.knife", color: "orange"),
        Category(name: "Transport", icon: "car.fill", color: "blue"),
        Category(name: "Shopping", icon: "bag.fill", color: "pink"),
        Category(name: "Bills", icon: "doc.text.fill", color: "purple"),
        Category(name: "Entertainment", icon: "tv.fill", color: "yellow"),
        Category(name: "Health", icon: "heart.fill", color: "red"),
        Category(name: "Education", icon: "book.fill", color: "indigo"),
        Category(name: "Other", icon: "ellipsis.circle.fill", color: "gray")
    ]
}
