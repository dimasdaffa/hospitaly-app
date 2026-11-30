//
//  PatientErrorMessage.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 30/11/26.
//

import Foundation

extension Error {
    /// Presents app-owned messages only. Framework errors and response bodies are diagnostic data.
    func patientMessage(_ fallback: String, rejected: String? = nil, missing: String? = nil) -> String {
        switch self {
        case let error as APIError:
            switch error {
            case .httpStatus(400), .httpStatus(422):
                return rejected ?? error.errorDescription ?? fallback
            case .httpStatus(404), .invalidRouteParameter:
                return missing ?? error.errorDescription ?? fallback
            default:
                return error.errorDescription ?? fallback
            }
        case let error as SessionError:
            return error.errorDescription ?? fallback
        case let error as TokenStoreError:
            return error.errorDescription ?? fallback
        default:
            return fallback
        }
    }
}
