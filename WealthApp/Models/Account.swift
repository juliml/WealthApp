//
//  Account.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-11-23.
//

import Foundation

/// A bank account with its current balance.
nonisolated struct Account: Identifiable, Sendable {
    let id = UUID()
    let holderName: String
    let balance: Double
    let currencyCode: String
}

/// A single account transaction (credit or debit).
nonisolated struct Transaction: Identifiable, Sendable {
    let id = UUID()
    let description: String
    let amount: Double
    let date: Date
    let category: String
}

/// An investment position held in the account.
nonisolated struct Position: Identifiable, Sendable {
    let id = UUID()
    let assetName: String
    let quantity: Double
    let currentValue: Double
}
