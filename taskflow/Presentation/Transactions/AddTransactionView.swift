//
//  AddTransactionView.swift
//  FinTrack Pro
//
//  Created by Nurgazy Zhangozy on 20.02.2026.
//

import SwiftUI

struct AddTransactionView: View {
    @ObservedObject var viewModel: TransactionsViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var amount = ""
    @State private var selectedCategory = Category.defaultCategories[0]
    @State private var description = ""
    @State private var selectedType: TransactionType = .expense
    @State private var date = Date()
    /// Local state for selected priority when creating a transaction.
    @State private var selectedPriority: TransactionPriority = .medium
    @State private var isLoading = false
    @State private var errorMessage: String?

    // MARK: - Subtasks state
    @State private var newSubtaskTitle: String = ""
    @State private var subtasks: [Subtask] = []
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Transaction Type") {
                    Picker("Type", selection: $selectedType) {
                        ForEach(TransactionType.allCases, id: \.self) { type in
                            HStack {
                                Image(systemName: type.icon)
                                Text(type.rawValue)
                            }
                            .tag(type)
                        }
                    }
                }
                
                Section("Amount") {
                    TextField("0.00", text: $amount)
                        .keyboardType(.decimalPad)
                }
                
                Section("Category") {
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(Category.defaultCategories, id: \.id) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.name)
                            }
                            .tag(category)
                        }
                    }
                }
                
                Section("Priority") {
                    Picker("Priority", selection: $selectedPriority) {
                        ForEach(TransactionPriority.allCases) { priority in
                            Text(priority.displayName.capitalized)
                                .tag(priority)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Description") {
                    TextField("Add note", text: $description)
                }

                Section("Subtasks") {
                    VStack(alignment: .leading, spacing: 8) {
                        TextField("New subtask title", text: $newSubtaskTitle)
                        
                        Button {
                            let trimmed = newSubtaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
                            guard !trimmed.isEmpty else { return }
                            subtasks.append(Subtask(title: trimmed))
                            newSubtaskTitle = ""
                        } label: {
                            HStack {
                                Image(systemName: "plus")
                                Text("Add Subtask")
                            }
                        }
                        
                        if subtasks.isEmpty {
                            Text("No subtasks yet")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(subtasks) { subtask in
                                Toggle(subtask.title, isOn: Binding(
                                    get: {
                                        subtasks.first(where: { $0.id == subtask.id })?.isCompleted ?? false
                                    },
                                    set: { newValue in
                                        if let idx = subtasks.firstIndex(where: { $0.id == subtask.id }) {
                                            subtasks[idx].isCompleted = newValue
                                        }
                                    }
                                ))
                            }
                        }
                    }
                }
                
                Section("Date") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
                
                if let error = errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("New Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTransaction()
                    }
                    .disabled(amount.isEmpty || Double(amount) == nil)
                }
            }
        }
    }
    
    private func saveTransaction() {
        guard let amountValue = Double(amount), amountValue > 0 else {
            errorMessage = "Please enter a valid amount"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        let transaction = Transaction(
            amount: amountValue,
            category: selectedCategory,
            description: description.isEmpty ? selectedCategory.name : description,
            date: date,
            type: selectedType,
            priority: selectedPriority,
            subtasks: subtasks
        )
        
        Task {
            do {
                try await viewModel.createTransaction(transaction)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}

#Preview {
    AddTransactionView(viewModel: TransactionsViewModel(transactionUseCase: TransactionUseCase(transactionRepository: TransactionRepositoryImpl(storageService: StorageService.shared))))
}
