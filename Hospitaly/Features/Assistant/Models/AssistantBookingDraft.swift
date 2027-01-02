//
//  AssistantBookingDraft.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 02/01/27.
//

import Foundation

struct AssistantBookingDraft: Codable, Hashable, Sendable {
    let doctor: AssistantRecommendedDoctor
    let date: String
    let time: String
    let reason: String
    var complaints: String? = nil
    var fee: Int? = nil
    var currency: String = "IDR"
    var paymentMethod: String = "Cash at Hospital"
    let idempotencyKey: String

    enum CodingKeys: String, CodingKey {
        case doctor
        case date
        case time
        case reason
        case complaints
        case fee
        case currency
        case paymentMethod = "payment_method"
        case idempotencyKey = "idempotency_key"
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

    static let sample = AssistantBookingDraft(
        doctor: .sampleCardiology,
        date: "2027-01-03",
        time: "09:00",
        reason: "Konsultasi jantung berdebar",
        fee: 250_000,
        currency: "IDR",
        paymentMethod: "Cash at Hospital",
        idempotencyKey: "44444444-4444-4444-8444-444444444401"
    )
}
