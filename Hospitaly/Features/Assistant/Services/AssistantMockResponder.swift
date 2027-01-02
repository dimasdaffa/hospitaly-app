//
//  AssistantMockResponder.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import Foundation

// ponytail: UI-slice mock responder for Xcode previews and local layout checks;
// will be replaced by a live POST /api/ai/triage service call after UI sign-off.
enum AssistantMockResponder {
    static func reply(for prompt: String) async -> AssistantMessage {
        try? await Task.sleep(for: .milliseconds(350))
        let lowered = prompt.lowercased()

        if lowered.contains("severe chest")
            || lowered.contains("nyeri dada menjalar")
            || lowered.contains("can't breathe")
            || lowered.contains("stroke")
            || lowered.contains("kejang")
            || lowered.contains("pingsan")
        {
            return AssistantMessage(
                id: UUID(),
                isFromPatient: false,
                text: "The symptoms you described may be a medical emergency. Please go to the nearest ER or call emergency services (119) right away. Do not wait for a routine appointment.",
                triageLevel: .emergency,
                needsHuman: true,
                disclaimer: "Medical emergency: call 119 or visit the nearest ER immediately."
            )
        }

        if lowered.contains("bpjs") || lowered.contains("referral") || lowered.contains("rujukan") {
            return AssistantMessage(
                id: UUID(),
                isFromPatient: false,
                text: "BPJS patients should bring an active BPJS card, KTP, and a valid FKTP referral letter (except for ER emergencies). You can upload copies ahead of time in Documents.",
                triageLevel: .info,
                citations: ["clinic_policy.md#kebijakan-bpjs-kesehatan-dan-rujukan"],
                disclaimer: AssistantMessage.standardDisclaimer
            )
        }

        if lowered.contains("reschedule") {
            return AssistantMessage(
                id: UUID(),
                isFromPatient: false,
                text: "Open an eligible visit in My Appointments, tap Reschedule to choose a new slot (status returns to Pending Approval), or ask me here to cancel an appointment.",
                triageLevel: .info,
                citations: ["clinic_policy.md#reschedule-dan-pembatalan-janji-temu"],
                disclaimer: AssistantMessage.standardDisclaimer
            )
        }

        if lowered.contains("cancel") || lowered.contains("batal") {
            return AssistantMessage(
                id: UUID(),
                isFromPatient: false,
                text: "I've prepared a cancellation request draft for your upcoming visit. Review the details and tap Confirm Cancellation to send it for admin review.",
                triageLevel: .info,
                cancellationDraft: .sample,
                disclaimer: AssistantMessage.standardDisclaimer
            )
        }

        if lowered.contains("book") || lowered.contains("daftar") || lowered.contains("janji") {
            return AssistantMessage(
                id: UUID(),
                isFromPatient: false,
                text: "Your booking draft is ready (Cash at Hospital). Review the schedule and fee below, then tap Confirm & Book (Cash) to submit.",
                triageLevel: .routine,
                bookingDraft: .sample,
                disclaimer: AssistantMessage.standardDisclaimer
            )
        }

        if lowered.contains("child") || lowered.contains("kid") || lowered.contains("anak") || lowered.contains("fever") {
            return AssistantMessage(
                id: UUID(),
                isFromPatient: false,
                text: "For mild fever or cough in children, a Pediatrics consultation is a good next step. Here is a specialist with an upcoming slot:",
                triageLevel: .routine,
                recommendedDoctors: [.samplePediatrics],
                disclaimer: AssistantMessage.standardDisclaimer
            )
        }

        if lowered.contains("flutter") || lowered.contains("palpit") || lowered.contains("heart") || lowered.contains("chest") {
            return AssistantMessage(
                id: UUID(),
                isFromPatient: false,
                text: "For mild palpitations without severe warning signs, consulting a Cardiology specialist is recommended. Tap below to view their profile and available slots:",
                triageLevel: .routine,
                recommendedDoctors: [.sampleCardiology],
                disclaimer: AssistantMessage.standardDisclaimer
            )
        }

        return AssistantMessage(
            id: UUID(),
            isFromPatient: false,
            text: "I couldn't find an exact policy match for that request yet. I've flagged this for the RS Permata Sehat admin team to follow up, or you can describe your symptoms so I can suggest a specialist.",
            triageLevel: .info,
            needsHuman: true,
            disclaimer: AssistantMessage.standardDisclaimer
        )
    }
}
