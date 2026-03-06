//
//  taskflowApp.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import SwiftUI
import UserNotifications

@main
struct taskflowApp: App {
    @StateObject private var authViewModel: AuthViewModel
    
    init() {
        let container = AppContainer.shared
        _authViewModel = StateObject(wrappedValue: AuthViewModel(authUseCase: container.authUseCase))
        
         // Ask for notification permissions early in the app lifecycle.
        NotificationService.shared.requestAuthorization()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView(authViewModel: authViewModel)
        }
    }
}
