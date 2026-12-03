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

enum FakeServiceError: Error {
    case falhaSimulada
}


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

@MainActor
final class AccountViewModelTests: XCTestCase {
    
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
