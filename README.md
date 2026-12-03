#  # WealthApp

A wealth/account-style iOS app built in SwiftUI as a one-week portfolio sprint (Nov 23–27, 2026). It shows an account balance, transactions and positions with a simulated backend, and it is deliberately small: every piece exists to demonstrate one decision.

**Live demo:** [add the video link from section 5 here]

## What it does

- Login → dashboard with total balance, transactions and positions (mock data in CAD)
- Loading, error with retry, and empty states on the dashboard
- Pull-to-refresh and cooperative cancellation of in-flight loads
- 🔒 Day 3: real session with a Keychain-stored token and Face ID / device-passcode unlock, plus sign-out
- 🔒 Day 4: unit tests (service, cache, ViewModel, Keychain, auth) and a UI test for login → dashboard → sign out
- Day 5: VoiceOver labels and Dynamic Type support throughout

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

## How to run

1. Open `WealthApp.xcodeproj` in Xcode (Swift 6 mode).
2. Run on a simulator (⌘R). No backend, no keys, no network — all data is simulated locally.
3. First launch shows "Entrar"; the session is then stored in the Keychain.
4. Run the tests with ⌘U. 🔒 Day 4: the UI test launches with `--reset-session` so it always starts at login.

## What is mocked (and why)

The login is simulated and the token is generated locally — a real app would get it from a server. The account data is fixed mock data with simulated latency. Nothing here talks to a real API, and that is intentional: the point of this sprint is the client-side architecture, concurrency, security and testing, not a backend.

## What I would do next

- Real API layer behind `AccountServiceProtocol` (the protocol already exists, so the swap is one type)
- Persisted cache across launches, and offline-first error handling
- Snapshot tests for the dashboard states

