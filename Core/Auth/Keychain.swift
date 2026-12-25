//
//  Keychain.swift
//  Dacite-UI
//
//  Saves small secrets on the device in Apple's encrypted storage, so they survive a relaunch.
//  Items stay on this device: they aren't synced or restored to another one.
//

import Foundation
import Security

struct Keychain {
    var service = "Dacite"

    func read(_ account: String) -> String? {
        var query = query(account)
        query[kSecReturnData] = true
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    /// Replaces what was saved; nil removes it. False if the device refused.
    @discardableResult
    func save(_ value: String?, for account: String) -> Bool {
        let removed = SecItemDelete(query(account) as CFDictionary)
        guard let value else { return removed == errSecSuccess || removed == errSecItemNotFound }
        var item = query(account)
        item[kSecValueData] = Data(value.utf8)
        item[kSecAttrAccessible] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        return SecItemAdd(item as CFDictionary, nil) == errSecSuccess
    }

    private func query(_ account: String) -> [CFString: Any] {
        [kSecClass: kSecClassGenericPassword, kSecAttrService: service, kSecAttrAccount: account]
    }
}
