import XCTest
@testable import taskflow

final class AnalyticsUseCaseTests: XCTestCase {
    
    private final class FakeTransactionRepository: TransactionRepository {
        var transactions: [Transaction] = []
        
        func getAllTransactions() async throws -> [Transaction] { transactions }
        func getTransaction(by id: String) async throws -> Transaction? { transactions.first { $0.id == id } }
        func createTransaction(_ transaction: Transaction) async throws { transactions.append(transaction) }
        func updateTransaction(_ transaction: Transaction) async throws {
            if let idx = transactions.firstIndex(where: { $0.id == transaction.id }) {
                transactions[idx] = transaction
            }
        }
        func deleteTransaction(id: String) async throws { transactions.removeAll { $0.id == id } }
        func getTransactions(by category: Category) async throws -> [Transaction] { transactions.filter { $0.category.id == category.id } }
        func getTransactions(from startDate: Date, to endDate: Date) async throws -> [Transaction] {
            transactions.filter { $0.date >= startDate && $0.date <= endDate }
        }
    }
    
    func testFinancialSummary() async throws {
        let repo = FakeTransactionRepository()
        let cat = Category.defaultCategories[0]
        repo.transactions = [
            Transaction(amount: 100, category: cat, description: "Salary", date: Date(), type: .income, priority: .medium),
            Transaction(amount: 40, category: cat, description: "Groceries", date: Date(), type: .expense, priority: .low)
        ]
        
        let useCase = AnalyticsUseCase(transactionRepository: repo)
        let summary = try await useCase.getFinancialSummary()
        
        XCTAssertEqual(summary.totalIncome, 100)
        XCTAssertEqual(summary.totalExpenses, 40)
        XCTAssertEqual(summary.balance, 60)
        XCTAssertEqual(summary.transactionsCount, 2)
    }
}

