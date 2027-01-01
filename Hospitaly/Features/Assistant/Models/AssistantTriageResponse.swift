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
    let citations: [String]
    let needsHuman: Bool
    let disclaimer: String?

    enum CodingKeys: String, CodingKey {
        case reply
        case intent
        case triageLevel = "triage_level"
        case recommendedDoctors = "recommended_doctors"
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
            citations: citations,
            needsHuman: needsHuman,
            disclaimer: disclaimer ?? AssistantMessage.standardDisclaimer
        )
    }
}
