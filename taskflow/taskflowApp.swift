//
//  taskflowApp.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import SwiftUI

@main
struct taskflowApp: App {
    @StateObject private var authViewModel: AuthViewModel
    
    init() {
        let container = AppContainer.shared
        _authViewModel = StateObject(wrappedValue: AuthViewModel(authUseCase: container.authUseCase))
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(authViewModel: authViewModel)
        }
    }
}
