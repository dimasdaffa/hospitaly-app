//
//  DoctorResponse.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import Foundation

struct DoctorResponse: Decodable, Sendable {
    struct Account: Decodable, Sendable {
        let id: UUID
    }

    struct Practice: Decodable, Sendable {
        let name: String
        let address: String?
        let room: String?
        let fee: Int?
        let currency: String?
    }

    struct Slot: Decodable, Sendable {
        let date: String
        let time: String
        let endTime: String
        let available: Bool
    }

    let id: UUID
    let name: String
    let specialty: String
    let experience: Int
    let rating: Double
    let bio: String?
    let license: String?
    let totalPatients: Int
    let avatarURL: String?
    let reviewCount: Int?
    let practice: Practice?
    let isFavorite: Bool?
    let nextAvailable: Slot?
    let userId: UUID?
    let user: Account?

    var messagingUserId: UUID? { userId ?? user?.id }
}

struct DoctorDirectoryFilters: Equatable {
    let search: String
    let specialty: String?
    let favoritesOnly: Bool
    let availableOnly: Bool
}

struct DoctorDirectoryPage {
    static let size = 10

    let doctors: [Doctor]
    let total: Int
    let specialties: [String]

    static func filtering(_ doctors: [Doctor], page: Int, filters: DoctorDirectoryFilters) -> Self {
        let matches = doctors.filter { doctor in
            let matchesSearch = filters.search.isEmpty || doctor.name.localizedStandardContains(filters.search)
                || doctor.specialty.localizedStandardContains(filters.search)
            return matchesSearch && (filters.specialty == nil || filters.specialty == doctor.specialty)
                && (!filters.favoritesOnly || doctor.isFavorite) && (!filters.availableOnly || doctor.isAvailable)
        }
        let rows = matches.dropFirst((page - 1) * size).prefix(size)
        return Self(
            doctors: Array(rows), total: matches.count, specialties: Set(doctors.map(\.specialty)).sorted()
        )
    }
}
