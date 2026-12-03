import Foundation
import XCTest

@testable import WealthApp

/// Tests for the Keychain-backed session token: save, load,
/// overwrite, delete.
///
/// These run against the simulator's real Keychain — the same one
/// the app uses — so `setUp`/`tearDown` always delete the token:
/// a leftover token would make the app open at the unlock screen.
/// Only throwaway test tokens are ever stored here.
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
    
    /// A saved token loads back unchanged.
    func testSalvarECarregarToken() {
        XCTAssertTrue(keychain.save(token: "token-teste-123"))
        XCTAssertEqual(keychain.loadToken(), "token-teste-123")
    }
    
    /// Saving twice replaces the token instead of failing with a
    /// duplicate-item error.
    func testSalvarDuasVezesSubstitui() {
        XCTAssertTrue(keychain.save(token: "primeiro"))
        XCTAssertTrue(keychain.save(token: "segundo"))
        XCTAssertEqual(keychain.loadToken(), "segundo")
    }
    
    /// Deleting removes the token.
    func testApagarRemoveOToken() {
        XCTAssertTrue(keychain.save(token: "temporario"))
        keychain.deleteToken()
        XCTAssertNil(keychain.loadToken())
    }
    
    /// With nothing stored, loading returns `nil` — the state the
    /// login screen reads as "no saved session".
    func testSemTokenCarregaNil() {
        XCTAssertNil(keychain.loadToken())
    }
}
