//
//  AuthViewModelTests.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-12-03.
//

import Foundation
import XCTest

@testable import WealthApp

@MainActor
final class AuthViewModelTests: XCTestCase {
    private let keychain = KeychainService()
    
    func testSignInCriaSessao() {
        keychain.deleteToken()
        defer { keychain.deleteToken() }
        let auth = AuthViewModel(keychain: keychain)
        XCTAssertFalse(auth.hasSavedSession)
        auth.signIn()
        XCTAssertTrue(auth.isAuthenticated)
        XCTAssertTrue(auth.hasSavedSession)
    }
    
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
