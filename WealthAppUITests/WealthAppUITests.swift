//
//  WealthAppUITests.swift
//  WealthAppUITests
//
//  Created by Juliana Lacerda on 2026-11-23.
//

import XCTest

/// End-to-end tests of the main flow, run against the real app.
///
/// Both tests launch with `--reset-session`, which deletes any
/// saved Keychain token at launch (see `WealthAppApp`), so they
/// always start signed out at the login screen — deterministic,
/// regardless of what a previous run left behind.
final class WealthAppUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }
    
    /// Login reaches the dashboard, with the holder's name and both
    /// sections visible once the simulated load (~1.2 s) lands.
    ///
    /// The formatted balance is intentionally not asserted: currency
    /// formatting follows the simulator's locale, and a test that
    /// breaks on locale is a test that lies.
    func testLoginLevaAoDashboard() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--reset-session"]
        app.launch()
        let entrar = app.buttons["Entrar"]
        XCTAssertTrue(entrar.waitForExistence(timeout: 5))
        entrar.tap()
        XCTAssertTrue(app.staticTexts["Juliana"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Transações"].exists)
        XCTAssertTrue(app.staticTexts["Posições"].exists)
    }
    
    /// Signing out from the dashboard returns to the login screen —
    /// and, because sign-out deletes the token, to "Entrar" rather
    /// than to the biometric unlock.
    func testSairVoltaParaLogin() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--reset-session"]
        app.launch()
        let entrar = app.buttons["Entrar"]
        XCTAssertTrue(entrar.waitForExistence(timeout: 5))
        entrar.tap()
        XCTAssertTrue(app.staticTexts["Juliana"].waitForExistence(timeout: 5))
        app.buttons["Sair"].tap()
        XCTAssertTrue(app.buttons["Entrar"].waitForExistence(timeout: 5))
    }
}
