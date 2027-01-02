//
//  AssistantTriageResponse.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import Foundation

struct AssistantTriageResponse: Decodable, Sendable {
    let reply: String
    let intent: String
    let triageLevel: AssistantTriageLevel
    let recommendedDoctors: [AssistantRecommendedDoctor]
    let bookingDraft: AssistantBookingDraft?
    let cancellationDraft: AssistantCancellationDraft?
    let citations: [String]
    let needsHuman: Bool
    let disclaimer: String?

    enum CodingKeys: String, CodingKey {
        case reply
        case intent
        case triageLevel = "triage_level"
        case recommendedDoctors = "recommended_doctors"
        case bookingDraft = "booking_draft"
        case cancellationDraft = "cancellation_draft"
        case citations
        case needsHuman = "needs_human"
        case disclaimer
    }

    func toMessage() -> AssistantMessage {
        AssistantMessage(
            id: UUID(),
            isFromPatient: false,
            text: reply,
            triageLevel: triageLevel,
            recommendedDoctors: recommendedDoctors,
            bookingDraft: bookingDraft,
            cancellationDraft: cancellationDraft,
            citations: citations,
            needsHuman: needsHuman,
            disclaimer: disclaimer ?? AssistantMessage.standardDisclaimer
        )
    }
}
