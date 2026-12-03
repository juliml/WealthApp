//
//  MockAccountServiceTests.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-12-03.
//

import Foundation
import XCTest

@testable import WealthApp

final class MockAccountServiceTests: XCTestCase {
    
    func testFetchAccountDevolveContaEsperada() async throws {
        let service = MockAccountService()
        let account = try await service.fetchAccount()
        XCTAssertEqual(account.holderName, "Juliana")
        XCTAssertEqual(account.balance, 12_480.75, accuracy: 0.001)
        XCTAssertEqual(account.currencyCode, "CAD")
    }
    
    func testFetchAllDevolveTresTransacoesETresPosicoes() async throws {
        let service = MockAccountService()
        let data = try await service.fetchAll()
        XCTAssertEqual(data.transactions.count, 3)
        XCTAssertEqual(data.positions.count, 3)
    }
    
    func testFetchAllRodaEmParalelo() async throws {
        let service = MockAccountService()
        let start = Date()
        _ = try await service.fetchAll()
        XCTAssertLessThan(Date().timeIntervalSince(start), 2.0)
    }
    
    func testSegundaBuscaUsaCacheEVoltaNaHora() async throws {
        let service = MockAccountService()
        _ = try await service.fetchAccount()
        let start = Date()
        _ = try await service.fetchAccount()
        XCTAssertLessThan(Date().timeIntervalSince(start), 0.5)
    }
    
    func testFetchCanceladoLancaCancellationError() async {
        let service = MockAccountService()
        let task = Task { try await service.fetchAccount() }
        task.cancel()
        let result = await task.result
        guard case .failure(let error) = result else {
            XCTFail("Esperava CancellationError, mas a busca completou.")
            return
        }
        XCTAssertTrue(error is CancellationError)
    }
}
