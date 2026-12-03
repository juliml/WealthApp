//
//  LoginView.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-11-23.
//

import SwiftUI

/// Entry screen. With no saved session it offers sign-in; with a
/// saved session it offers biometric unlock instead.
struct LoginView: View {
    var auth: AuthViewModel
    
    var body: some View {
        VStack(spacing: 24) {
            Text("WealthApp")
                .font(.largeTitle.bold())
                .accessibilityAddTraits(.isHeader)
            Text("Sua conta, em um só lugar.")
                .foregroundStyle(.secondary)
            
            if auth.hasSavedSession {
                Button(auth.isUnlocking ? "Desbloqueando…" : "Desbloquear com \(auth.biometryLabel())") {
                    Task { await auth.unlockWithBiometrics() }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(auth.isUnlocking)
                
                if let errorMessage = auth.errorMessage {
                    Text(errorMessage)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.red)
                }
                
                Button("Apagar sessão salva") {
                    auth.signOut()
                }
                .font(.footnote)
            } else {
                Button("Entrar") {
                    auth.signIn()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                
                if let errorMessage = auth.errorMessage {
                    Text(errorMessage)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.red)
                }
                
                Text("Na primeira entrada, sua sessão é guardada com segurança no Keychain.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
    }
}

