//
//  AssistantTriageRequest.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import Foundation

struct AssistantTriageRequest: Encodable, Sendable {
    let message: String
    let conversationId: String?
    let history: [AssistantChatTurn]

    enum CodingKeys: String, CodingKey {
        case message
        case conversationId = "conversation_id"
        case history
    }
}
