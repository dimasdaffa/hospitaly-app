//
//  AssistantMessage.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import Foundation

struct AssistantMessage: Identifiable, Hashable, Sendable {
    let id: UUID
    let isFromPatient: Bool
    let text: String
    var triageLevel: AssistantTriageLevel = .info
    var recommendedDoctors: [AssistantRecommendedDoctor] = []
    var citations: [String] = []
    var needsHuman: Bool = false
    var disclaimer: String? = nil
    var timestamp: Date = .now

    static let standardDisclaimer =
        "This guidance helps you navigate RS Permata Sehat services and specialists. It is not a medical diagnosis or prescription."

    static let welcome = AssistantMessage(
        id: UUID(uuidString: "AAAAAAAA-AAAA-4AAA-8AAA-000000000001")!,
        isFromPatient: false,
        text: "Hello! I'm the RS Permata Sehat Care Assistant. Share mild symptoms to find the right specialist, or ask about BPJS, clinic hours, and appointments.",
        triageLevel: .info,
        disclaimer: standardDisclaimer
    )

    static let sampleTriageConversation: [AssistantMessage] = [
        .welcome,
        AssistantMessage(
            id: UUID(uuidString: "AAAAAAAA-AAAA-4AAA-8AAA-000000000002")!,
            isFromPatient: true,
            text: "My chest has felt mildly fluttery for 2 days. Which specialist should I see?"
        ),
        AssistantMessage(
            id: UUID(uuidString: "AAAAAAAA-AAAA-4AAA-8AAA-000000000003")!,
            isFromPatient: false,
            text: "For mild palpitations without severe chest pain or shortness of breath, consulting a Cardiology specialist is recommended. Here is the next available specialist:",
            triageLevel: .routine,
            recommendedDoctors: [.sampleCardiology],
            disclaimer: standardDisclaimer
        ),
        AssistantMessage(
            id: UUID(uuidString: "AAAAAAAA-AAAA-4AAA-8AAA-000000000004")!,
            isFromPatient: true,
            text: "Now I have severe chest pain radiating to my left arm and shortness of breath."
        ),
        AssistantMessage(
            id: UUID(uuidString: "AAAAAAAA-AAAA-4AAA-8AAA-000000000005")!,
            isFromPatient: false,
            text: "The symptoms you described may be a medical emergency. Please go to the nearest ER or call emergency services (119) right away. Do not wait for a routine booking.",
            triageLevel: .emergency,
            needsHuman: true,
            disclaimer: "Medical emergency: call 119 or visit the nearest ER immediately."
        )
    ]
}
