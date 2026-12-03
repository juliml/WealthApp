#  # WealthApp

A wealth/account-style iOS app built in SwiftUI as a one-week portfolio sprint. It shows an account balance, transactions and positions with a simulated backend, and it is deliberately small: every piece exists to demonstrate one decision.

## What it does

- Sign-in creates a session whose token is stored in the Keychain — never in UserDefaults — and sign-out deletes it
- A saved session locks the app: reopening requires Face ID or the device passcode
- Dashboard with total balance, transactions and positions (mock data in CAD), fetched in parallel with Swift Concurrency
- Every state has a screen: loading, error with retry, content, and an empty-state fallback
- Pull-to-refresh, and in-flight loads cancel cooperatively when you leave the screen — cancelling never surfaces as an error
- Accessibility throughout: VoiceOver reads each row as a single sentence, and the layout adapts to the largest Dynamic Type sizes
- A test suite covering the service, the actor cache, both view models, the Keychain and the auth flow, plus a UI test for login → dashboard → sign out

## Stack

- Swift 6, SwiftUI, MVVM with `@Observable` ViewModels
- Swift Concurrency: `async let` parallel fetches, an `AccountCache` actor, cooperative cancellation
- Security: Keychain (`kSecAttrAccessibleWhenUnlockedThisDeviceOnly`), LocalAuthentication with `.deviceOwnerAuthentication` (Face ID or device passcode)
- Testing: XCTest, `@testable import`, a configurable fake service, launch-argument state reset (`--reset-session`) for UI tests

## Architecture

```
WealthApp/
├── App/WealthAppApp.swift        # builds both ViewModels on the MainActor
├── Models/                       # Account, Transaction, Position (Sendable)
├── Services/                     # MockAccountService, AccountCache, KeychainService
├── ViewModels/                   # AccountViewModel, AuthViewModel (@MainActor)
└── Views/                        # LoginView, DashboardView
```

- **Why MVVM here:** the ViewModels own loading/error state and the service calls, so the Views stay declarative and the state machine is testable without UI.
- **Why `async let`:** the three fetches (account, transactions, positions) are independent, so they run in parallel — ~1.2s instead of ~2.7s in series — and the actor cache makes the second fetch instant.
- **Why Keychain, never UserDefaults:** UserDefaults is plaintext on disk; the Keychain item is encrypted by the system and never enters a backup (`ThisDeviceOnly`). The token is never logged — debugging uses booleans, not values.
- **Why `.deviceOwnerAuthentication`:** it accepts Face ID *or* the device passcode, which works in the simulator and is better UX than biometrics-only.


## What is mocked (and why)

The login is simulated and the token is generated locally — a real app would get it from a server. The account data is fixed mock data with simulated latency. Nothing here talks to a real API, and that is intentional: the point of this sprint is the client-side architecture, concurrency, security and testing, not a backend.



