//
//  AssistantDraftStatus.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 02/01/27.
//

import Foundation

enum AssistantDraftStatus: Hashable, Sendable {
    case pending
    case submitting
    case confirmed(referenceNumber: String, statusTitle: String)
    case failed(String)
}
