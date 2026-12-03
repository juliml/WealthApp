//
//  WealthAppApp.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-11-23.
//

import SwiftUI

@main
struct WealthAppApp: App {
    @State private var authViewModel: AuthViewModel
    @State private var viewModel: AccountViewModel
    
    init() {
        // UI tests launch with --reset-session so they always
        // start signed out, at the login screen.
        if CommandLine.arguments.contains("--reset-session") {
            KeychainService().deleteToken()
        }
        // Both view models are @MainActor; the app's init runs on
        // the main actor at launch, so they are built inside
        // `MainActor.assumeIsolated`, with dependencies injected
        // explicitly (no default arguments).
        _authViewModel = State(initialValue: MainActor.assumeIsolated {
            AuthViewModel(keychain: KeychainService())
        })
        _viewModel = State(initialValue: MainActor.assumeIsolated {
            AccountViewModel(service: MockAccountService())
        })
    }
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                if authViewModel.isAuthenticated {
                    DashboardView(viewModel: viewModel) {
                        authViewModel.signOut()
                    }
                } else {
                    LoginView(auth: authViewModel)
                }
            }
        }
    }
}
