//
//  BiometricAuthError.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import Foundation

enum BiometricAuthError: LocalizedError, Equatable {
    case cancelled
    case unavailable
    case failed

    var errorDescription: String? {
        switch self {
        case .cancelled:
            "Authentication was cancelled."
        case .unavailable:
            "Biometric authentication isn’t available on this device."
        case .failed:
            "We couldn’t verify your identity. Try again or sign in with your password."
        }
    }
}
