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
    var bookingDraft: AssistantBookingDraft? = nil
    var cancellationDraft: AssistantCancellationDraft? = nil
    var draftStatus: AssistantDraftStatus = .pending
    var citations: [String] = []
    var needsHuman: Bool = false
    var disclaimer: String? = nil
    var timestamp: Date = .now

    static let standardDisclaimer =
        "This guidance helps you navigate RS Permata Sehat services and specialists. It is not a medical diagnosis or prescription."

    static let welcome = AssistantMessage(
        id: UUID(uuidString: "AAAAAAAA-AAAA-4AAA-8AAA-000000000001")!,
        isFromPatient: false,
        text: "Hello! I'm the RS Permata Sehat Care Assistant. Describe mild symptoms to find a specialist, book or cancel an appointment (Cash at Hospital), or ask about BPJS and clinic hours.",
        triageLevel: .info,
        disclaimer: standardDisclaimer
    )

    static let sampleDraftConversation: [AssistantMessage] = [
        .welcome,
        AssistantMessage(
            id: UUID(uuidString: "AAAAAAAA-AAAA-4AAA-8AAA-000000000010")!,
            isFromPatient: true,
            text: "Book Dr. Aris tomorrow at 09:00 for mild palpitations."
        ),
        AssistantMessage(
            id: UUID(uuidString: "AAAAAAAA-AAAA-4AAA-8AAA-000000000011")!,
            isFromPatient: false,
            text: "Your booking draft is ready. Please review the details and tap Confirm & Book (Cash) to submit.",
            triageLevel: .routine,
            bookingDraft: .sample,
            disclaimer: standardDisclaimer
        ),
        AssistantMessage(
            id: UUID(uuidString: "AAAAAAAA-AAAA-4AAA-8AAA-000000000012")!,
            isFromPatient: true,
            text: "Actually I need to cancel REF-33333333 due to a meeting conflict."
        ),
        AssistantMessage(
            id: UUID(uuidString: "AAAAAAAA-AAAA-4AAA-8AAA-000000000013")!,
            isFromPatient: false,
            text: "I've prepared a cancellation request draft below. Tap Confirm Cancellation to send it for admin review.",
            triageLevel: .info,
            cancellationDraft: .sample,
            disclaimer: standardDisclaimer
        )
    ]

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
