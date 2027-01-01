//
//  BiometricKind.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

enum BiometricKind: Equatable, Identifiable, Sendable {
    case faceID
    case touchID

    var id: Self { self }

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
