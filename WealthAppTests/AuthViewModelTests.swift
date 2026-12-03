//
//  AuthViewModelTests.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-12-03.
//

import Foundation
import XCTest

@testable import WealthApp

/// Tests for the session lifecycle: sign-in creates a stored
/// session; sign-out destroys it.
///
/// Biometric unlock is deliberately not unit-tested:
/// `LAContext.evaluatePolicy` needs the user at the device, so it
/// is covered manually and by the UI tests instead.
@MainActor
final class AuthViewModelTests: XCTestCase {
    private let keychain = KeychainService()
    
    /// Sign-in authenticates and leaves a token in the Keychain.
    func testSignInCriaSessao() {
        keychain.deleteToken()
        defer { keychain.deleteToken() }
        let auth = AuthViewModel(keychain: keychain)
        XCTAssertFalse(auth.hasSavedSession)
        auth.signIn()
        XCTAssertTrue(auth.isAuthenticated)
        XCTAssertTrue(auth.hasSavedSession)
    }
    
    /// Sign-out de-authenticates and removes the stored token, so
    /// the next launch starts at sign-in, not at unlock.
    func testSignOutApagaSessao() {
        keychain.deleteToken()
        defer { keychain.deleteToken() }
        let auth = AuthViewModel(keychain: keychain)
        auth.signIn()
        auth.signOut()
        XCTAssertFalse(auth.isAuthenticated)
        XCTAssertFalse(auth.hasSavedSession)
        XCTAssertNil(keychain.loadToken())
    }
}
