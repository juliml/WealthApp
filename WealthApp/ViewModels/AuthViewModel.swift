//
//  AuthViewModel.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-12-03.
//

import Foundation
import LocalAuthentication
import Observation

/// Owns the session state: sign-in, biometric unlock, sign-out.
///
/// Authentication is separate from `AccountViewModel` so the
/// dashboard never deals with credentials or the Keychain.
@MainActor
@Observable
final class AuthViewModel {
    private let keychain: KeychainService
    
    var isAuthenticated = false
    var isUnlocking = false
    var errorMessage: String?
    
    /// Whether a session token is already stored, in which case
    /// the app asks for biometrics instead of showing sign-in.
    var hasSavedSession: Bool {
        keychain.loadToken() != nil
    }
    
    init(keychain: KeychainService) {
        self.keychain = keychain
    }
    
    /// Signs in and stores the session token in the Keychain.
    /// (Simulated: in production the token would come from a server.)
    func signIn() {
        errorMessage = nil
        let token = "mock-session-\(UUID().uuidString)"
        guard keychain.save(token: token) else {
            errorMessage = "Não foi possível guardar sua sessão. Tente novamente."
            return
        }
        isAuthenticated = true
    }
    
    /// Unlocks a saved session with Face ID / Touch ID, falling
    /// back to the device passcode — hence
    /// `.deviceOwnerAuthentication` rather than biometrics-only.
    func unlockWithBiometrics() async {
        let context = LAContext()
        isUnlocking = true
        errorMessage = nil
        defer { isUnlocking = false }
        do {
            let ok = try await context.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "Desbloqueie para ver sua conta"
            )
            isAuthenticated = ok
        } catch let error as LAError {
            switch error.code {
            case .userCancel, .systemCancel:
                errorMessage = "Autenticação cancelada."
            case .userFallback:
                errorMessage = "Use o código do aparelho para entrar."
            default:
                errorMessage = "Não foi possível desbloquear. Tente novamente."
            }
        } catch {
            errorMessage = "Não foi possível desbloquear. Tente novamente."
        }
    }
    
    /// Deletes the stored token and returns to the login screen.
    func signOut() {
        keychain.deleteToken()
        isAuthenticated = false
    }
    
    /// "Face ID", "Touch ID", or "código do aparelho", matching
    /// what the device can actually offer.
    func biometryLabel() -> String {
        let context = LAContext()
        var evaluationError: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &evaluationError) else {
            return "código do aparelho"
        }
        switch context.biometryType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        default: return "código do aparelho"
        }
    }
}
