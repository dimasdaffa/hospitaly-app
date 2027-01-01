//
//  BiometricKind.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

// ponytail: pure UI/domain enum; map from LAContext.biometryType when wiring LocalAuthentication.
enum BiometricKind: Equatable, Sendable {
    case faceID
    case touchID

    var displayName: String {
        switch self {
        case .faceID: "Face ID"
        case .touchID: "Touch ID"
        }
    }

    var symbolName: String {
        switch self {
        case .faceID: "faceid"
        case .touchID: "touchid"
        }
    }
}
