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
        "Book an appointment with a Cardiologist",
        "Help me cancel my upcoming appointment",
        "BPJS referral requirements"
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

        let history = messages
            .filter { $0.id != AssistantMessage.welcome.id }
            .suffix(8)
            .map {
                AssistantChatTurn(
                    role: $0.isFromPatient ? "user" : "assistant",
                    content: String($0.text.prefix(1000))
                )
            }

        errorMessage = nil
        messages.append(AssistantMessage(id: UUID(), isFromPatient: true, text: cleaned))
        draft = ""
        isThinking = true
        defer { isThinking = false }

        do {
            let response = try await actions.send(cleaned, conversationID, history)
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

    func confirmBooking(for messageID: UUID, using actions: AssistantActions) async {
        guard let index = messages.firstIndex(where: { $0.id == messageID }),
              let draft = messages[index].bookingDraft else { return }

        switch messages[index].draftStatus {
        case .pending, .failed:
            break
        case .submitting, .confirmed:
            return
        }

        messages[index].draftStatus = .submitting
        do {
            let appointment = try await actions.confirmBooking(draft)
            messages[index].draftStatus = .confirmed(
                referenceNumber: appointment.referenceNumber,
                statusTitle: appointment.status.title
            )
            messages.append(AssistantMessage(
                id: UUID(),
                isFromPatient: false,
                text: "Appointment booked (\(appointment.referenceNumber)) — status: \(appointment.status.title). Please pay cash at the hospital cashier upon arrival.",
                triageLevel: .info,
                disclaimer: AssistantMessage.standardDisclaimer
            ))
        } catch is CancellationError {
            messages[index].draftStatus = .pending
        } catch APIError.httpStatus(409) {
            messages[index].draftStatus = .failed(
                "This slot is no longer available. Ask Care Assistant for another time."
            )
        } catch {
            messages[index].draftStatus = .failed(
                error.patientMessage("Couldn’t confirm your booking. Please try again.")
            )
        }
    }

    func confirmCancellation(for messageID: UUID, using actions: AssistantActions) async {
        guard let index = messages.firstIndex(where: { $0.id == messageID }),
              let draft = messages[index].cancellationDraft else { return }

        switch messages[index].draftStatus {
        case .pending, .failed:
            break
        case .submitting, .confirmed:
            return
        }

        messages[index].draftStatus = .submitting
        do {
            let appointment = try await actions.confirmCancellation(draft)
            messages[index].draftStatus = .confirmed(
                referenceNumber: appointment.referenceNumber,
                statusTitle: appointment.status.title
            )
            messages.append(AssistantMessage(
                id: UUID(),
                isFromPatient: false,
                text: "Cancellation request submitted for \(appointment.referenceNumber) — status: \(appointment.status.title). Our admin team will review it shortly.",
                triageLevel: .info,
                disclaimer: AssistantMessage.standardDisclaimer
            ))
        } catch is CancellationError {
            messages[index].draftStatus = .pending
        } catch APIError.httpStatus(409) {
            messages[index].draftStatus = .failed(
                "This appointment can no longer be cancelled because its status has changed."
            )
        } catch {
            messages[index].draftStatus = .failed(
                error.patientMessage("Couldn’t submit cancellation. Please try again.")
            )
        }
    }
}
