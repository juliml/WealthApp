//
//  DashboardView.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-11-23.
//

import SwiftUI

/// The account dashboard: balance, transactions and positions.
///
/// Renders one state at a time from the view model — loading,
/// error, content, or a fallback — so every state has a screen
/// and no state can render blank.
struct DashboardView: View {
    var viewModel: AccountViewModel
    var onSignOut: () -> Void
    
    var body: some View {
        Group {
            if viewModel.isLoading, viewModel.account == nil {
                ProgressView("Carregando sua conta…")
            } else if let errorMessage = viewModel.errorMessage, viewModel.account == nil {
                VStack(spacing: 16) {
                    Text(errorMessage)
                        .multilineTextAlignment(.center)
                    Button("Tentar novamente") {
                        viewModel.startLoading()
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityHint("Tenta carregar a conta de novo")
                }
                .padding()
            } else if let account = viewModel.account {
                List {
                    Section("Saldo total") {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(account.balance.formatted(.currency(code: account.currencyCode)))
                                .font(.title.bold())
                            Text(account.holderName)
                                .foregroundStyle(.secondary)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Saldo total, \(account.balance.formatted(.currency(code: account.currencyCode))), \(account.holderName)")
                    }
                    
                    Section("Transações") {
                        ForEach(viewModel.transactions) { transaction in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(transaction.description)
                                    Text(transaction.category)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(transaction.amount.formatted(.currency(code: account.currencyCode)))
                                    .foregroundStyle(transaction.amount < 0 ? .red : .green)
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel("\(transaction.description), \(transaction.amount.formatted(.currency(code: account.currencyCode))), \(transaction.category)")
                        }
                    }
                    
                    Section("Posições") {
                        ForEach(viewModel.positions) { position in
                            HStack {
                                Text(position.assetName)
                                Spacer()
                                Text(position.currentValue.formatted(.currency(code: account.currencyCode)))
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel("\(position.assetName), valor atual \(position.currentValue.formatted(.currency(code: account.currencyCode)))")
                        }
                    }
                }
                .navigationTitle("Minha conta")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Sair") {
                            onSignOut()
                        }
                    }
                }
                .refreshable {
                    await viewModel.reload()
                }
            } else {
                ContentUnavailableView {
                    Label("Sua conta não carregou", systemImage: "exclamationmark.triangle")
                } description: {
                    Text("Toque para tentar de novo.")
                } actions: {
                    Button("Tentar novamente") {
                        viewModel.startLoading()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .task {
            viewModel.startLoading()
        }
    }
}

