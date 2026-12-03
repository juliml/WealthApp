//
//  AccountViewModelTests.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-12-03.
//

import Foundation
import Testing
import XCTest

@testable import WealthApp

/// Error thrown by `FakeAccountService` when a test sets `shouldFail`.
enum FakeServiceError: Error {
    case falhaSimulada
}

/// A configurable stand-in for `AccountServiceProtocol`.
///
/// Returns fixed data instantly (or after a configured delay) and can
/// be forced to fail, which keeps the view model tests fast and
/// deterministic — no simulated network latency.
final class FakeAccountService: AccountServiceProtocol, @unchecked Sendable {
    var account = Account(holderName: "Teste", balance: 100, currencyCode: "CAD")
    var transactions = [
        Transaction(description: "Teste", amount: 10, date: .now, category: "Teste")
    ]
    var positions = [
        Position(assetName: "Teste", quantity: 1, currentValue: 50)
    ]
    var shouldFail = false
    var delay: Duration = .zero
    
    func fetchAccount() async throws -> Account {
        if delay > .zero { try await Task.sleep(for: delay) }
        if shouldFail { throw FakeServiceError.falhaSimulada }
        return account
    }
    
    func fetchTransactions() async throws -> [Transaction] {
        if delay > .zero { try await Task.sleep(for: delay) }
        if shouldFail { throw FakeServiceError.falhaSimulada }
        return transactions
    }
    
    func fetchPositions() async throws -> [Position] {
        if delay > .zero { try await Task.sleep(for: delay) }
        if shouldFail { throw FakeServiceError.falhaSimulada }
        return positions
    }
}

/// Tests for the dashboard's state machine: success, error + retry,
/// loading, and silent cancellation.
///
/// The view model is `@MainActor`, so the suite is too — otherwise
/// Swift 6 refuses to construct it from a test.
@MainActor
final class AccountViewModelTests: XCTestCase {
    
    /// A successful load fills account, transactions and positions,
    /// and clears the loading and error states.
    func testCarregaContaComSucesso() async {
        let viewModel = AccountViewModel(service: FakeAccountService())
        await viewModel.reload()
        XCTAssertEqual(viewModel.account?.holderName, "Teste")
        XCTAssertEqual(viewModel.account?.balance, 100)
        XCTAssertEqual(viewModel.transactions.count, 1)
        XCTAssertEqual(viewModel.positions.count, 1)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    /// A failed load surfaces an error and no account; retrying with
    /// a healthy service recovers and clears the error — the exact
    /// path behind the dashboard's "Tentar novamente" button.
    func testErroMostraMensagemERetryFunciona() async {
        let fake = FakeAccountService()
        fake.shouldFail = true
        let viewModel = AccountViewModel(service: fake)
        
        await viewModel.reload()
        XCTAssertNil(viewModel.account)
        XCTAssertNotNil(viewModel.errorMessage)
        
        fake.shouldFail = false
        await viewModel.reload()
        XCTAssertNotNil(viewModel.account)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    /// While a load is in flight, `isLoading` is on; when it lands,
    /// the account is set and `isLoading` turns off.
    func testMostraLoadingDuranteCarregamento() async {
        let fake = FakeAccountService()
        fake.delay = .milliseconds(800)
        let viewModel = AccountViewModel(service: fake)
        viewModel.startLoading()
        try? await Task.sleep(for: .milliseconds(200))
        XCTAssertTrue(viewModel.isLoading)
        for _ in 0..<50 where viewModel.account == nil {
            try? await Task.sleep(for: .milliseconds(100))
        }
        XCTAssertNotNil(viewModel.account)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    /// Cancelling mid-load is not an error: no account, no error
    /// message, loading off.
    func testCancelarNaoMostraErro() async {
        let fake = FakeAccountService()
        fake.delay = .milliseconds(800)
        let viewModel = AccountViewModel(service: fake)
        viewModel.startLoading()
        try? await Task.sleep(for: .milliseconds(200))
        viewModel.cancelLoading()
        try? await Task.sleep(for: .milliseconds(200))
        XCTAssertNil(viewModel.account)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
}
