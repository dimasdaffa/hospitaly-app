//
//  DoctorListViewModel.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import Foundation
import Observation

@Observable
final class DoctorListViewModel {
    enum Phase: Equatable {
        case loading
        case loaded
        case failed(String)
    }

    var searchText = "" { didSet { if oldValue != searchText { page = 1 } } }
    var selectedSpecialty: String? { didSet { if oldValue != selectedSpecialty { page = 1 } } }
    var favoritesOnly = false { didSet { if oldValue != favoritesOnly { page = 1 } } }
    var availableOnly = false { didSet { if oldValue != availableOnly { page = 1 } } }

    private(set) var doctors: [Doctor] = []
    private(set) var specialties: [String] = []
    private(set) var total = 0
    private(set) var page = 1
    private var loadedFilters: DoctorDirectoryFilters?
    private var loadedPage = 1

    private(set) var phase: Phase = .loading
    private(set) var loadAttempt = 0
    private(set) var favoriteDoctorIDs: Set<Doctor.ID> = []
    private(set) var savingFavoriteIDs: Set<Doctor.ID> = []
    var favoriteError: String?
    @ObservationIgnored private var currentRequest: UUID?

    init(doctors: [Doctor]? = nil) {
        if let doctors {
            self.doctors = doctors
            total = doctors.count
            specialties = Set(doctors.map(\.specialty)).sorted()
            favoriteDoctorIDs = Set(doctors.filter(\.isFavorite).map(\.id))
            phase = .loaded
        }
    }

    var filters: DoctorDirectoryFilters {
        DoctorDirectoryFilters(
            search: searchText.trimmingCharacters(in: .whitespacesAndNewlines),
            specialty: selectedSpecialty, favoritesOnly: favoritesOnly, availableOnly: availableOnly
        )
    }

    var pageCount: Int { max(1, (total + DoctorDirectoryPage.size - 1) / DoctorDirectoryPage.size) }

    func selectPage(_ page: Int) {
        self.page = max(1, min(page, pageCount))
    }

    func load(
        debouncingSearch: Bool = false,
        using request: @MainActor (Int, DoctorDirectoryFilters) async throws -> DoctorDirectoryPage
    ) async {
        guard !Task.isCancelled else { return }
        let requestedFilters = filters
        let requestedPage = page
        let previous = phase
        let id = UUID()
        currentRequest = id
        if loadedFilters != requestedFilters || loadedPage != requestedPage { doctors = [] }
        phase = .loading

        do {
            if debouncingSearch && loadedFilters?.search != requestedFilters.search && !requestedFilters.search.isEmpty {
                try await Task.sleep(for: .milliseconds(250))
            }
            let result = try await request(requestedPage, requestedFilters)
            try Task.checkCancellation()
            guard currentRequest == id, filters == requestedFilters, page == requestedPage else { return }
            total = result.total
            specialties = result.specialties
            if requestedPage > pageCount {
                selectPage(pageCount)
                return
            }
            doctors = result.doctors
            favoriteDoctorIDs = Set(result.doctors.filter(\.isFavorite).map(\.id))
            loadedFilters = requestedFilters
            loadedPage = requestedPage
            phase = .loaded
        } catch {
            guard currentRequest == id, filters == requestedFilters, page == requestedPage else { return }
            phase = Task.isCancelled || error is CancellationError ? previous : .failed(error.localizedDescription)
        }
    }

    func retry() {
        guard phase != .loading, savingFavoriteIDs.isEmpty else { return }
        loadAttempt += 1
    }

    func resetFilters() {
        searchText = ""
        selectedSpecialty = nil
        favoritesOnly = false
        availableOnly = false
    }

    static func previewPage(_ doctors: [Doctor], page: Int, filters: DoctorDirectoryFilters) -> DoctorDirectoryPage {
        let matches = doctors.filter { doctor in
            let matchesSearch = filters.search.isEmpty || doctor.name.localizedStandardContains(filters.search)
                || doctor.specialty.localizedStandardContains(filters.search)
            return matchesSearch && (filters.specialty == nil || filters.specialty == doctor.specialty)
                && (!filters.favoritesOnly || doctor.isFavorite) && (!filters.availableOnly || doctor.isAvailable)
        }
        let rows = matches.dropFirst((page - 1) * DoctorDirectoryPage.size).prefix(DoctorDirectoryPage.size)
        return DoctorDirectoryPage(
            doctors: Array(rows), total: matches.count, specialties: Set(doctors.map(\.specialty)).sorted()
        )
    }

    func toggleFavorite(
        _ doctorID: Doctor.ID, using request: (@MainActor (String, Bool) async throws -> Void)?
    ) async {
        guard phase != .loading, !Task.isCancelled, savingFavoriteIDs.insert(doctorID).inserted else { return }
        let shouldFavorite = !favoriteDoctorIDs.contains(doctorID)
        defer { savingFavoriteIDs.remove(doctorID) }

        do {
            if let request { try await request(doctorID, shouldFavorite) }
            if shouldFavorite {
                favoriteDoctorIDs.insert(doctorID)
            } else {
                favoriteDoctorIDs.remove(doctorID)
            }
            if request != nil { loadAttempt += 1 }
        } catch where !Task.isCancelled && !(error is CancellationError) {
            favoriteError = error.localizedDescription
        } catch {
            return
        }
    }
}
