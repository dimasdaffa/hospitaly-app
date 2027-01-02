//
//  AssistantActions.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import Foundation

struct AssistantActions {
    let send: @MainActor (String, String, [AssistantChatTurn]) async throws -> AssistantMessage
    let displayDoctor: @MainActor (AssistantRecommendedDoctor) -> Doctor
    let confirmBooking: @MainActor (AssistantBookingDraft) async throws -> Appointment
    let confirmCancellation: @MainActor (AssistantCancellationDraft) async throws -> Appointment

    static let preview = AssistantActions(
        send: { prompt, _, _ in await AssistantMockResponder.reply(for: prompt) },
        displayDoctor: { $0.toDoctor() },
        confirmBooking: { draft in
            let start = ClinicDate.date(day: draft.date, time: draft.time) ?? .now
            let slot = AppointmentSlot(start: start, end: start.addingTimeInterval(1_800), isAvailable: false)
            return Appointment(
                doctor: draft.doctor.toDoctor(),
                slot: slot,
                reason: draft.reason,
                complaints: draft.complaints ?? "",
                status: .pending,
                referenceNumber: "REF-\(draft.idempotencyKey.prefix(8))"
            )
        },
        confirmCancellation: { draft in
            let start = ClinicDate.date(day: draft.date, time: draft.time) ?? .now
            let slot = AppointmentSlot(start: start, end: start.addingTimeInterval(1_800), isAvailable: false)
            let doctor = Doctor(
                id: draft.appointmentId,
                name: draft.doctorName,
                specialty: draft.specialty,
                hospital: "RS Permata Sehat",
                rating: 0,
                reviewCount: nil,
                experienceYears: 0,
                nextAvailable: nil,
                license: nil,
                patientCount: 0,
                bio: nil,
                practiceLocation: "RS Permata Sehat",
                consultationFee: nil,
                usesDemoSchedule: false
            )
            return Appointment(
                id: UUID(uuidString: draft.appointmentId) ?? UUID(),
                doctor: doctor,
                slot: slot,
                reason: draft.reason,
                complaints: draft.note ?? "",
                status: .cancellationRequested,
                referenceNumber: draft.referenceNumber
            )
        }
    )
}
