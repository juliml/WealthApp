//
//  KeychainService.swift
//  WealthApp
//
//  Created by Juliana Lacerda on 2026-12-03.
//

import Foundation
import Security

/// Stores the session token in the Keychain.
///
/// The token is never written to UserDefaults (plaintext on disk)
/// and never logged. `WhenUnlockedThisDeviceOnly` keeps it out of
/// backups and off other devices.
struct KeychainService: Sendable {
    private let service = "WealthApp.session"
    private let account = "session-token"
    
    private var baseQuery: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
    }
    
    /// Saves the token, replacing any previously stored one.
    /// - Returns: `true` if the Keychain accepted the item.
    @discardableResult
    func save(token: String) -> Bool {
        guard let data = token.data(using: .utf8) else { return false }
        _ = SecItemDelete(baseQuery as CFDictionary)
        var query = baseQuery
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        return SecItemAdd(query as CFDictionary, nil) == errSecSuccess
    }
    
    /// The stored token, or `nil` if there is no saved session.
    func loadToken() -> String? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data,
              let token = String(data: data, encoding: .utf8) else {
            return nil
        }
        return token
    }
    
    /// Removes the stored token, ending the saved session.
    func deleteToken() {
        _ = SecItemDelete(baseQuery as CFDictionary)
    }
}
