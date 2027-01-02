//
//  AssistantService.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import Foundation

struct AssistantService: Sendable {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func triage(
        message: String, conversationID: String, history: [AssistantChatTurn], token: String
    ) async throws -> AssistantMessage {
        let request = AssistantTriageRequest(
            message: message, conversationId: conversationID, history: history
        )
        let response: AssistantTriageResponse = try await client.post(
            "api/ai/triage",
            body: request,
            token: token,
            timeout: 60
        )
        return response.toMessage()
    }

    func displayDoctor(_ recommended: AssistantRecommendedDoctor) -> Doctor {
        let resolvedAvatar = recommended.avatarURL.flatMap { client.publicImageURL($0) }
        var doctor = recommended.toDoctor()
        doctor.avatarURL = resolvedAvatar
        return doctor
    }
}
