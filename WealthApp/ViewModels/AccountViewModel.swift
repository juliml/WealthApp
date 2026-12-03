//
//  AccountViewModel.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-11-23.
//

import Foundation
import Observation

/// Owns the dashboard's loading state and data.
///
/// Every dashboard state — loading, error, content, empty — is
/// driven from the properties here, so the view stays declarative
/// and the whole state machine is testable without UI.
@MainActor
@Observable
final class AccountViewModel {
    private let service: AccountServiceProtocol
    
    var account: Account?
    var transactions: [Transaction] = []
    var positions: [Position] = []
    var isLoading = false
    var errorMessage: String?
    
    private var loadTask: Task<Void, Never>?
    
    init(service: AccountServiceProtocol) {
        self.service = service
    }
    
    /// Starts loading, unless a load is already in flight.
    /// Called from the view's `.task`, which cancels when the
    /// view disappears.
    func startLoading() {
        guard loadTask == nil else { return }
        loadTask = Task { await load() }
    }
    
    /// Cancels the in-flight load, if any. Cancellation is silent:
    /// it never surfaces as an error to the user.
    func cancelLoading() {
        loadTask?.cancel()
        loadTask = nil
    }
    
    /// Reloads and waits for completion — the pull-to-refresh path,
    /// so the refresh indicator only ends when the data arrives.
    func reload() async {
        cancelLoading()
        await load()
    }
    
    private func load() async {
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            loadTask = nil
        }
        do {
            let data = try await service.fetchAll()
            account = data.account
            transactions = data.transactions
            positions = data.positions
        } catch is CancellationError {
            return
        } catch {
            errorMessage = "Não foi possível carregar sua conta. Tente novamente."
        }
    }
}
