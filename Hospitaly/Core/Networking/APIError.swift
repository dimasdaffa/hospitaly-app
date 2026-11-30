//
//  APIError.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import Foundation

enum APIError: LocalizedError {
    case invalidConfiguration
    case connectionFailed
    case offline
    case timedOut
    case invalidResponse
    case invalidPayload
    case invalidRouteParameter
    case httpStatus(Int)

    var errorDescription: String? {
        switch self {
        case .invalidConfiguration:
            "Hospitaly isn’t set up to connect. Install the latest version of the app and try again."
        case .connectionFailed:
            "Couldn’t connect to Hospitaly. Check your internet connection and try again."
        case .offline:
            "You’re offline. Reconnect to the internet and try again."
        case .timedOut, .httpStatus(408), .httpStatus(504):
            "This is taking longer than expected. Try again in a moment."
        case .invalidResponse, .invalidPayload:
            "Hospitaly couldn’t read the information it received. Try again in a moment."
        case .invalidRouteParameter, .httpStatus(404), .httpStatus(410):
            "This item may have been moved or removed. Refresh and try again."
        case .httpStatus(400), .httpStatus(422):
            "Hospitaly couldn’t accept this request. Review your entries or selections and try again."
        case .httpStatus(401):
            "Your session has ended. Sign in again to continue."
        case .httpStatus(403):
            "Your account doesn’t have access to this item or action."
        case .httpStatus(409):
            "This item has changed. Refresh to see the latest information before trying again."
        case .httpStatus(413):
            "This file is too large. Choose a smaller file and try again."
        case .httpStatus(415):
            "This file format isn’t supported. Choose a different file type."
        case .httpStatus(429):
            "Too many requests were made. Wait a moment and try again."
        case .httpStatus(let status) where (500...599).contains(status):
            "Hospitaly is temporarily unavailable. Try again in a moment."
        case .httpStatus:
            "Hospitaly couldn’t complete this request. Try again in a moment."
        }
    }
}
