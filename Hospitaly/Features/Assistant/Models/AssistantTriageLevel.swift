//
//  AssistantTriageLevel.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import Foundation

enum AssistantTriageLevel: String, Codable, Hashable, Sendable {
    case info
    case routine
    case urgent
    case emergency
}
