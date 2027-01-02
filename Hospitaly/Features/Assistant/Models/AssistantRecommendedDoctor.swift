//
//  AssistantRecommendedDoctor.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import Foundation

struct AssistantRecommendedDoctor: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let userId: String
    let name: String
    let specialty: String
    let rating: Double
    let experience: Int
    var avatarURL: String? = nil
    var fee: Int? = nil
    var currency: String = "IDR"
    var nextAvailableDate: String? = nil
    var nextAvailableTime: String? = nil

    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case name
        case specialty
        case rating
        case experience
        case avatarURL = "avatar_url"
        case fee
        case currency
        case nextAvailableDate = "next_available_date"
        case nextAvailableTime = "next_available_time"
    }

    var nextAvailableLabel: String? {
        guard let date = nextAvailableDate, let time = nextAvailableTime else {
            return nextAvailableDate
        }
        return "\(date), \(time)"
    }

    func toDoctor(resolvingAvatarWith baseURL: URL? = nil) -> Doctor {
        let resolvedAvatar: URL? = {
            guard let avatarURL, !avatarURL.isEmpty else { return nil }
            if let direct = URL(string: avatarURL), direct.scheme != nil {
                return direct
            }
            return baseURL.flatMap { URL(string: avatarURL, relativeTo: $0)?.absoluteURL }
        }()

        return Doctor(
            id: id,
            name: name,
            specialty: specialty,
            hospital: "RS Permata Sehat",
            portraitName: nil,
            rating: rating,
            reviewCount: nil,
            experienceYears: experience,
            nextAvailable: nextAvailableLabel,
            license: nil,
            patientCount: 0,
            bio: nil,
            practiceLocation: "RS Permata Sehat",
            consultationFee: fee,
            avatarURL: resolvedAvatar,
            usesDemoSchedule: false,
            consultationCurrency: currency,
            userId: UUID(uuidString: userId)
        )
    }
}

extension AssistantRecommendedDoctor {
    static let sampleCardiology = AssistantRecommendedDoctor(
        id: "11111111-1111-4111-8111-111111111101",
        userId: "22222222-2222-4222-8222-222222222201",
        name: "Dr. Aris Pratama, Sp.JP",
        specialty: "Cardiology",
        rating: 4.9,
        experience: 12,
        fee: 250_000,
        currency: "IDR",
        nextAvailableDate: "2027-01-02",
        nextAvailableTime: "09:00"
    )

    static let samplePediatrics = AssistantRecommendedDoctor(
        id: "11111111-1111-4111-8111-111111111102",
        userId: "22222222-2222-4222-8222-222222222202",
        name: "Dr. Nadia Kusuma, Sp.A",
        specialty: "Pediatrics",
        rating: 4.8,
        experience: 9,
        fee: 200_000,
        currency: "IDR",
        nextAvailableDate: "2027-01-02",
        nextAvailableTime: "10:30"
    )
}
