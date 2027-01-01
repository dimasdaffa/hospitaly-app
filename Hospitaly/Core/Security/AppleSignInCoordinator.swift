//
//  AppleSignInCoordinator.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import AuthenticationServices
import CryptoKit
import Foundation
import Security

struct AppleSignInCoordinator: Sendable {
    let credentialState: @Sendable (_ userID: String) async -> ASAuthorizationAppleIDProvider.CredentialState

    static let preview = Self(
        credentialState: { _ in .authorized }
    )

    static let live = Self(
        credentialState: { userID in
            (try? await ASAuthorizationAppleIDProvider().credentialState(forUserID: userID)) ?? .notFound
        }
    )

    static func randomNonce(length: Int = 32) -> String {
        precondition(length > 0)
        let charset = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        var result = ""
        result.reserveCapacity(length)

        var remainingLength = length
        while remainingLength > 0 {
            var randoms = [UInt8](repeating: 0, count: 16)
            let errorCode = SecRandomCopyBytes(kSecRandomDefault, randoms.count, &randoms)
            if errorCode != errSecSuccess {
                fatalError("Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)")
            }

            for random in randoms {
                if remainingLength == 0 {
                    break
                }
                if random < charset.count {
                    result.append(charset[Int(random)])
                    remainingLength -= 1
                }
            }
        }

        return result
    }

    static func sha256Hex(_ input: String) -> String {
        SHA256.hash(data: Data(input.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
    }
}
