//
//  WealthAppUITests.swift
//  WealthAppUITests
//
//  Created by Juliana Lacerda on 2026-11-23.
//

import XCTest

final class WealthAppUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }
    
    /// Fluxo principal: login → dashboard com saldo, transações e posições.
    /// O `--reset-session` (Passo 0b) garante que o app abra no botão
    /// "Entrar" mesmo que o Dia 3 tenha deixado uma sessão salva.
    func testLoginLevaAoDashboard() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--reset-session"]
        app.launch()
        let entrar = app.buttons["Entrar"]
        XCTAssertTrue(entrar.waitForExistence(timeout: 5))
        entrar.tap()
        // O dashboard leva ~1,2s para carregar (latência simulada do Dia 2).
        XCTAssertTrue(app.staticTexts["Juliana"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Transações"].exists)
        XCTAssertTrue(app.staticTexts["Posições"].exists)
    }
    
    /// 🔒 Dia 3: sair apaga o token e volta para a tela de login.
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
