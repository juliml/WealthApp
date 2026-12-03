//
//  KeychainServiceTests.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-12-03.
//

import Foundation
import XCTest

@testable import WealthApp

final class KeychainServiceTests: XCTestCase {
    private let keychain = KeychainService()
    
    override func setUp() {
        super.setUp()
        keychain.deleteToken()
    }
    
    override func tearDown() {
        keychain.deleteToken()
        super.tearDown()
    }
    
    func testSalvarECarregarToken() {
        XCTAssertTrue(keychain.save(token: "token-teste-123"))
        XCTAssertEqual(keychain.loadToken(), "token-teste-123")
    }
    
    func testSalvarDuasVezesSubstitui() {
        XCTAssertTrue(keychain.save(token: "primeiro"))
        XCTAssertTrue(keychain.save(token: "segundo"))
        XCTAssertEqual(keychain.loadToken(), "segundo")
    }
    
    func testApagarRemoveOToken() {
        XCTAssertTrue(keychain.save(token: "temporario"))
        keychain.deleteToken()
        XCTAssertNil(keychain.loadToken())
    }
    
    func testSemTokenCarregaNil() {
        XCTAssertNil(keychain.loadToken())
    }
}
