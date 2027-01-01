//
//  BiometricAuthenticator.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import Foundation
import LocalAuthentication

struct BiometricAuthenticator: Sendable {
    let availableBiometric: @Sendable () -> BiometricKind?
    let authenticate: @Sendable (_ reason: String) async throws -> Void

    static let unavailable = Self(
        availableBiometric: { nil },
        authenticate: { _ in throw BiometricAuthError.unavailable }
    )

    static let live = Self(
        availableBiometric: {
            let context = LAContext()
            var error: NSError?
            let canUseBiometrics = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
            let isLockout = (error as? LAError)?.code == .biometryLockout

            guard canUseBiometrics || isLockout else { return nil }

            switch context.biometryType {
            case .faceID:
                return .faceID
            case .touchID:
                return .touchID
            default:
                return nil
            }
        },
        authenticate: { reason in
            let context = LAContext()
            do {
                let success = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)
                guard success else { throw BiometricAuthError.failed }
            } catch let error as BiometricAuthError {
                throw error
            } catch let error as LAError {
                switch error.code {
                case .userCancel, .appCancel, .systemCancel:
                    throw BiometricAuthError.cancelled
                case .biometryNotAvailable, .biometryNotEnrolled, .passcodeNotSet:
                    throw BiometricAuthError.unavailable
                default:
                    throw BiometricAuthError.failed
                }
            } catch {
                throw BiometricAuthError.failed
            }
        }
    )
}
