//
//  MockAccountService.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-11-23.
//

import Foundation

/// Everything the dashboard needs, fetched in one value.
nonisolated struct DashboardData: Sendable {
    let account: Account
    let transactions: [Transaction]
    let positions: [Position]
}

/// The data source behind the dashboard.
///
/// The view model depends only on this protocol, so a real API
/// client can replace the mock without touching any view code.
protocol AccountServiceProtocol: Sendable {
    func fetchAccount() async throws -> Account
    func fetchTransactions() async throws -> [Transaction]
    func fetchPositions() async throws -> [Position]
}

extension AccountServiceProtocol {
    /// Fetches account, transactions and positions in parallel.
    func fetchAll() async throws -> DashboardData {
        async let account = fetchAccount()
        async let transactions = fetchTransactions()
        async let positions = fetchPositions()
        return try await DashboardData(
            account: account,
            transactions: transactions,
            positions: positions
        )
    }
}

/// In-memory cache for the dashboard data.
///
/// As an actor, it serializes access to its state, so concurrent
/// fetches can read and write it without data races.
actor AccountCache {
    private var account: Account?
    private var transactions: [Transaction]?
    private var positions: [Position]?
    
    func cachedAccount() -> Account? { account }
    func cachedTransactions() -> [Transaction]? { transactions }
    func cachedPositions() -> [Position]? { positions }
    
    func store(account: Account) { self.account = account }
    func store(transactions: [Transaction]) { self.transactions = transactions }
    func store(positions: [Position]) { self.positions = positions }
}

/// Simulated backend: fixed data with artificial latency,
/// cached after the first fetch.
nonisolated struct MockAccountService: AccountServiceProtocol {
    private let cache = AccountCache()
    
    func fetchAccount() async throws -> Account {
        if let cached = await cache.cachedAccount() { return cached }
        try await Task.sleep(for: .milliseconds(600))
        try Task.checkCancellation()
        let account = Account(holderName: "Juliana", balance: 12_480.75, currencyCode: "CAD")
        await cache.store(account: account)
        return account
    }
    
    func fetchTransactions() async throws -> [Transaction] {
        if let cached = await cache.cachedTransactions() { return cached }
        try await Task.sleep(for: .milliseconds(900))
        try Task.checkCancellation()
        let transactions = [
            Transaction(description: "Depósito — salário", amount: 3_200, date: .now, category: "Renda"),
            Transaction(description: "Supermercado", amount: -184.90, date: .now.addingTimeInterval(-86_400), category: "Mercado"),
            Transaction(description: "Assinatura de streaming", amount: -16.99, date: .now.addingTimeInterval(-2 * 86_400), category: "Lazer")
        ]
        await cache.store(transactions: transactions)
        return transactions
    }
    
    func fetchPositions() async throws -> [Position] {
        if let cached = await cache.cachedPositions() { return cached }
        try await Task.sleep(for: .milliseconds(1_200))
        try Task.checkCancellation()
        let positions = [
            Position(assetName: "ETF S&P/TSX", quantity: 42, currentValue: 3_180.40),
            Position(assetName: "Ações — Banco Canadense", quantity: 25, currentValue: 2_450.00),
            Position(assetName: "Fundo de renda fixa", quantity: 100, currentValue: 5_120.35)
        ]
        await cache.store(positions: positions)
        return positions
    }
}
