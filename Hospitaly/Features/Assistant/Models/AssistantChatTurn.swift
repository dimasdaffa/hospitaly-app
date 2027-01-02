//
//  AssistantChatTurn.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 02/01/27.
//

import Foundation

struct AssistantChatTurn: Encodable, Hashable, Sendable {
    let role: String
    let content: String
}
