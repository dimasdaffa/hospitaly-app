//
//  AssistantViewModel.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import Foundation
import Observation

@Observable
@MainActor
final class AssistantViewModel {
    var messages: [AssistantMessage]
    var draft = ""
    var isThinking = false
    var errorMessage: String?

    private var conversationID = UUID().uuidString

    let starterPrompts: [String] = [
        "Chest feels fluttery — which specialist?",
        "BPJS referral requirements",
        "How do I reschedule an appointment?",
        "Severe chest pain & shortness of breath"
    ]

    init(messages: [AssistantMessage] = [.welcome]) {
        self.messages = messages
    }

    var trimmedDraft: String {
        draft.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canSend: Bool {
        !trimmedDraft.isEmpty && !isThinking
    }

    var showsStarterPrompts: Bool {
        messages.count == 1 && !isThinking
    }

    var canReset: Bool {
        messages.count > 1 && !isThinking
    }

    func reset() {
        guard !isThinking else { return }
        messages = [.welcome]
        draft = ""
        errorMessage = nil
        conversationID = UUID().uuidString
    }

    func sendPrompt(_ prompt: String, using actions: AssistantActions) async {
        let cleaned = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, !isThinking else { return }

        errorMessage = nil
        messages.append(AssistantMessage(id: UUID(), isFromPatient: true, text: cleaned))
        draft = ""
        isThinking = true
        defer { isThinking = false }

        do {
            let response = try await actions.send(cleaned, conversationID)
            messages.append(response)
        } catch is CancellationError {
            return
        } catch {
            errorMessage = error.patientMessage("Care Assistant couldn’t respond right now. Please try again.")
        }
    }

    func send(using actions: AssistantActions) async {
        await sendPrompt(draft, using: actions)
    }
}
