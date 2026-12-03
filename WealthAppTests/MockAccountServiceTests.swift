//
//  MockAccountServiceTests.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-12-03.
//

import Foundation
import XCTest

@testable import WealthApp

/// Tests for the simulated backend itself: the data it returns,
/// parallel fetching, the actor cache, and cancellation.
///
/// Each test builds its own service — the cache is per instance,
/// so no test can leak cached data into another.
final class MockAccountServiceTests: XCTestCase {
    
    /// The mock account matches the data the dashboard displays.
    func testFetchAccountDevolveContaEsperada() async throws {
        let service = MockAccountService()
        let account = try await service.fetchAccount()
        XCTAssertEqual(account.holderName, "Juliana")
        XCTAssertEqual(account.balance, 12_480.75, accuracy: 0.001)
        XCTAssertEqual(account.currencyCode, "CAD")
    }
    
    /// `fetchAll` returns the full dashboard payload.
    func testFetchAllDevolveTresTransacoesETresPosicoes() async throws {
        let service = MockAccountService()
        let data = try await service.fetchAll()
        XCTAssertEqual(data.transactions.count, 3)
        XCTAssertEqual(data.positions.count, 3)
    }
    
    /// The three fetches run in parallel (`async let`): their
    /// latencies (600 + 900 + 1200 ms) would take ~2.7 s in series,
    /// so finishing under 2 s proves they overlap. The margin
    /// absorbs slow machines; if this test ever turns flaky, raise
    /// the margin rather than deleting the test.
    func testFetchAllRodaEmParalelo() async throws {
        let service = MockAccountService()
        let start = Date()
        _ = try await service.fetchAll()
        XCTAssertLessThan(Date().timeIntervalSince(start), 2.0)
    }
    
    /// A second fetch of the same data is served from the actor
    /// cache and returns effectively instantly.
    func testSegundaBuscaUsaCacheEVoltaNaHora() async throws {
        let service = MockAccountService()
        _ = try await service.fetchAccount()
        let start = Date()
        _ = try await service.fetchAccount()
        XCTAssertLessThan(Date().timeIntervalSince(start), 0.5)
    }
    
    /// A fetch cancelled before it completes throws
    /// `CancellationError` — the signal the view model treats as
    /// "the user left", not as a failure.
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
