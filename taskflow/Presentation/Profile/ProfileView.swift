//
//  ProfileView.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel: ProfileViewModel
    @Binding var isAuthenticated: Bool
    
    init(viewModel: ProfileViewModel, isAuthenticated: Binding<Bool>) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _isAuthenticated = isAuthenticated
    }
    
    var body: some View {
        NavigationStack {
            List {
                if let user = viewModel.currentUser {
                    Section {
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.blue)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.name)
                                    .font(.headline)
                                Text(user.email)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding(.vertical, 8)
                    }
                }
                
                Section("Settings") {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                    
                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("About", systemImage: "info.circle")
                    }
                }
                
                Section {
                    Button(role: .destructive) {
                        Task {
                            await viewModel.logout()
                            isAuthenticated = false
                        }
                    } label: {
                        HStack {
                            Spacer()
                            if viewModel.isLoading {
                                ProgressView()
                            } else {
                                Text("Sign Out")
                            }
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}

struct SettingsView: View {
    @AppStorage("currency") private var currency = "USD"
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    
    var body: some View {
        List {
            Section("Preferences") {
                Picker("Currency", selection: $currency) {
                    Text("USD").tag("USD")
                    Text("EUR").tag("EUR")
                    Text("KZT").tag("KZT")
                }
                
                Toggle("Notifications", isOn: $notificationsEnabled)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AboutView: View {
    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("FinTrack Pro")
                        .font(.headline)
                    Text("Version 1.0.0")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 8)
            }
            
            Section("About") {
                Text("FinTrack Pro is a financial tracking application built with Clean Architecture principles. It helps you manage your income and expenses efficiently.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Section("Developer") {
                Text("Zhangozy Nurgazy")
                    .font(.subheadline)
            }
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ProfileView(
        viewModel: ProfileViewModel(authUseCase: AuthUseCase(authRepository: AuthRepositoryImpl(storageService: StorageService.shared))),
        isAuthenticated: .constant(true)
    )
}
