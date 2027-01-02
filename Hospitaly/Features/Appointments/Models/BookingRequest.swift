//
//  BookingRequest.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import Foundation

struct BookingRequest: Encodable, Sendable {
    let doctorId: String
    let date: String
    let time: String
    let reason: String
    let complaints: String?
    let idempotencyKey: UUID

    enum CodingKeys: String, CodingKey {
        case doctorId, date, time, reason, complaints
    }

    init(doctor: Doctor, slot: AppointmentSlot, reason: String, complaints: String?, idempotencyKey: UUID = UUID()) {
        self.init(
            doctorId: doctor.id,
            date: ClinicDate.dayString(slot.start),
            time: ClinicDate.clockString(slot.start),
            reason: reason,
            complaints: complaints,
            idempotencyKey: idempotencyKey
        )
    }

    init(
        doctorId: String, date: String, time: String, reason: String, complaints: String?,
        idempotencyKey: UUID = UUID()
    ) {
        self.doctorId = doctorId
        self.date = date
        self.time = time
        self.reason = reason
        self.complaints = complaints
        self.idempotencyKey = idempotencyKey
    }
}
