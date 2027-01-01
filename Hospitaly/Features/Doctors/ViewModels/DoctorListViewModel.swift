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

    private static let freshWindow: TimeInterval = 120

    private(set) var phase: Phase = .loading
    private(set) var isLoading = false
    private(set) var loadAttempt = 0
    private(set) var favoriteDoctorIDs: Set<Doctor.ID> = []
    private(set) var savingFavoriteIDs: Set<Doctor.ID> = []
    var favoriteError: String?
    @ObservationIgnored private var currentRequest: UUID?
    @ObservationIgnored private var lastLoadedAt: Date?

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
        force: Bool = false,
        using request: @MainActor (Int, DoctorDirectoryFilters) async throws -> DoctorDirectoryPage
    ) async {
        guard !Task.isCancelled else { return }
        let requestedFilters = filters
        let requestedPage = page
        let isSameQuery = loadedFilters == requestedFilters && loadedPage == requestedPage
        if !force, isSameQuery, phase == .loaded, let lastLoadedAt,
           Date.now.timeIntervalSince(lastLoadedAt) < Self.freshWindow {
            return
        }
        let hasExistingData = isSameQuery && !doctors.isEmpty
        let previous = phase
        let id = UUID()
        currentRequest = id
        if !isSameQuery { doctors = [] }
        if !hasExistingData { phase = .loading }
        isLoading = true
        defer {
            if currentRequest == id {
                currentRequest = nil
                isLoading = false
            }
        }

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
            lastLoadedAt = .now
            phase = .loaded
        } catch {
            guard currentRequest == id, filters == requestedFilters, page == requestedPage else { return }
            if Task.isCancelled || error is CancellationError {
                phase = previous
            } else if hasExistingData && !force {
                phase = .loaded
            } else {
                phase = .failed(error.patientMessage(
                    "Try loading the doctor directory again.",
                    rejected: "Clear your search and filters, then try again.",
                    missing: "The doctor directory is currently unavailable. Try again in a moment."
                ))
            }
        }
    }

    func retry() {
        guard !isLoading, savingFavoriteIDs.isEmpty else { return }
        lastLoadedAt = nil
        loadAttempt += 1
    }

    func resetFilters() {
        searchText = ""
        selectedSpecialty = nil
        favoritesOnly = false
        availableOnly = false
    }

    func toggleFavorite(
        _ doctorID: Doctor.ID, using request: (@MainActor (String, Bool) async throws -> Void)?
    ) async {
        guard !isLoading, !Task.isCancelled, savingFavoriteIDs.insert(doctorID).inserted else { return }
        let shouldFavorite = !favoriteDoctorIDs.contains(doctorID)
        defer { savingFavoriteIDs.remove(doctorID) }

        do {
            if let request { try await request(doctorID, shouldFavorite) }
            if shouldFavorite {
                favoriteDoctorIDs.insert(doctorID)
            } else {
                favoriteDoctorIDs.remove(doctorID)
            }
            if request != nil {
                lastLoadedAt = nil
                loadAttempt += 1
            }
        } catch where !Task.isCancelled && !(error is CancellationError) {
            favoriteError = error.patientMessage(
                "Your favorites couldn’t be updated. Try again.",
                missing: "This doctor is no longer in the directory. Refresh the list."
            )
        } catch {
            return
        }
    }
}
