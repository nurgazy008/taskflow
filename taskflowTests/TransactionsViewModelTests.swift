import XCTest
@testable import taskflow

final class TransactionsViewModelTests: XCTestCase {
    
    private final class FakeTransactionRepository: TransactionRepository {
        var transactions: [Transaction] = []
        
        func getAllTransactions() async throws -> [Transaction] {
            transactions
        }
        
        func getTransaction(by id: String) async throws -> Transaction? {
            transactions.first { $0.id == id }
        }
        
        func createTransaction(_ transaction: Transaction) async throws {
            transactions.append(transaction)
        }
        
        func updateTransaction(_ transaction: Transaction) async throws {
            if let idx = transactions.firstIndex(where: { $0.id == transaction.id }) {
                transactions[idx] = transaction
            }
        }
        
        func deleteTransaction(id: String) async throws {
            transactions.removeAll { $0.id == id }
        }
        
        func getTransactions(by category: Category) async throws -> [Transaction] {
            transactions.filter { $0.category.id == category.id }
        }
        
        func getTransactions(from startDate: Date, to endDate: Date) async throws -> [Transaction] {
            transactions.filter { $0.date >= startDate && $0.date <= endDate }
        }
    }
    
    func testFilteringBySearchText() async throws {
        let repo = FakeTransactionRepository()
        repo.transactions = [
            Transaction(amount: 10, category: Category.defaultCategories[0], description: "Coffee", date: Date(), type: .expense, priority: .low),
            Transaction(amount: 100, category: Category.defaultCategories[1], description: "Taxi", date: Date(), type: .expense, priority: .high)
        ]
        
        let useCase = TransactionUseCase(transactionRepository: repo)
        let viewModel = TransactionsViewModel(transactionUseCase: useCase)
        
        await viewModel.loadTransactions()
        XCTAssertEqual(viewModel.filteredTransactions.count, 2)
        
        viewModel.searchText = "cof"
        XCTAssertEqual(viewModel.filteredTransactions.count, 1)
        XCTAssertEqual(viewModel.filteredTransactions.first?.description, "Coffee")
    }
    
    func testFilteringByPriority() async throws {
        let repo = FakeTransactionRepository()
        repo.transactions = [
            Transaction(amount: 10, category: Category.defaultCategories[0], description: "Low item", date: Date(), type: .expense, priority: .low),
            Transaction(amount: 20, category: Category.defaultCategories[0], description: "High item", date: Date(), type: .expense, priority: .high)
        ]
        
        let useCase = TransactionUseCase(transactionRepository: repo)
        let viewModel = TransactionsViewModel(transactionUseCase: useCase)
        
        await viewModel.loadTransactions()
        XCTAssertEqual(viewModel.filteredTransactions.count, 2)
        
        viewModel.selectedPriority = .high
        XCTAssertEqual(viewModel.filteredTransactions.count, 1)
        XCTAssertEqual(viewModel.filteredTransactions.first?.priority, .high)
    }
}

