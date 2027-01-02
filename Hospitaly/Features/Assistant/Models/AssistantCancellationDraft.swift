//
//  AssistantCancellationDraft.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 02/01/27.
//

import Foundation

struct AssistantCancellationDraft: Codable, Hashable, Sendable {
    let appointmentId: String
    let referenceNumber: String
    let doctorName: String
    var specialty: String = ""
    let date: String
    let time: String
    let currentStatus: String
    let reason: String
    var note: String? = nil

    enum CodingKeys: String, CodingKey {
        case appointmentId = "appointment_id"
        case referenceNumber = "reference_number"
        case doctorName = "doctor_name"
        case specialty
        case date
        case time
        case currentStatus = "current_status"
        case reason
        case note
    }

    var scheduleLabel: String {
        guard let parsed = ClinicDate.date(day: date, time: time) else {
            return "\(date), \(time)"
        }
        let day = ClinicDate.label(
            parsed,
            as: .dateTime.weekday(.abbreviated).day().month(.abbreviated).year().locale(Locale(identifier: "en_US"))
        )
        return "\(day), \(ClinicDate.time(parsed))"
    }

    static let sample = AssistantCancellationDraft(
        appointmentId: "33333333-3333-4333-8333-333333333301",
        referenceNumber: "REF-33333333",
        doctorName: "Dr. Aris Pratama, Sp.JP",
        specialty: "Cardiology",
        date: "2027-01-03",
        time: "09:00",
        currentStatus: "approved",
        reason: "Bentrok jadwal rapat kerja"
    )
}
