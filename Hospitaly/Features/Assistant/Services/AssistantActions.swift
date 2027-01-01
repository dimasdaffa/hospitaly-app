//
//  AssistantActions.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import Foundation

struct AssistantActions {
    let send: @MainActor (String, String) async throws -> AssistantMessage
    let displayDoctor: @MainActor (AssistantRecommendedDoctor) -> Doctor

    static let preview = AssistantActions(
        send: { prompt, _ in await AssistantMockResponder.reply(for: prompt) },
        displayDoctor: { $0.toDoctor() }
    )
}
