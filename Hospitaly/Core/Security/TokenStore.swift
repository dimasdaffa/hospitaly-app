//
//  TokenStore.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import Foundation
import Security

struct TokenStore {
    let account: String

    private let service = "com.dimasdaffa.Hospitaly.session"
    private let profileService = "com.dimasdaffa.Hospitaly.profile"

    private func query(service: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }

    func read() throws -> String? {
        guard let data = try readData(service: service) else {
            return nil
        }
        guard let token = String(data: data, encoding: .utf8), !token.isEmpty else {
            throw TokenStoreError.invalidToken
        }

        return token
    }

    func save(_ token: String) throws {
        try saveData(Data(token.utf8), service: service)
    }

    func readProfile() -> UserProfile? {
        guard let data = try? readData(service: profileService) else {
            return nil
        }
        return try? JSONDecoder().decode(UserProfile.self, from: data)
    }

    func saveProfile(_ profile: UserProfile) throws {
        let data = try JSONEncoder().encode(profile)
        try saveData(data, service: profileService)
    }

    func remove() throws {
        let tokenStatus = SecItemDelete(query(service: service) as CFDictionary)
        let profileStatus = SecItemDelete(query(service: profileService) as CFDictionary)
        guard tokenStatus == errSecSuccess || tokenStatus == errSecItemNotFound,
              profileStatus == errSecSuccess || profileStatus == errSecItemNotFound else {
            throw TokenStoreError.unavailable
        }
    }

    private func readData(service: String) throws -> Data? {
        var lookup = query(service: service)
        lookup[kSecReturnData as String] = true
        lookup[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = SecItemCopyMatching(lookup as CFDictionary, &result)

        if status == errSecItemNotFound {
            return nil
        }

        guard status == errSecSuccess else { throw TokenStoreError.unavailable }
        guard let data = result as? Data else {
            throw TokenStoreError.invalidToken
        }

        return data
    }

    private func saveData(_ data: Data, service: String) throws {
        let lookup = query(service: service)
        let attributes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        let status = SecItemUpdate(lookup as CFDictionary, attributes as CFDictionary)

        if status == errSecItemNotFound {
            let item = lookup.merging(attributes) { _, newValue in newValue }
            guard SecItemAdd(item as CFDictionary, nil) == errSecSuccess else {
                throw TokenStoreError.unavailable
            }
        } else if status != errSecSuccess {
            throw TokenStoreError.unavailable
        }
    }
}
