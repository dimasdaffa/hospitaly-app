//
//  CarePlanViewModel.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import Foundation
import Observation

@Observable
final class CarePlanViewModel {
    enum Phase: Equatable {
        case loading
        case loaded([CarePlanEntry])
        case failed(String)
    }

    private static let freshWindow: TimeInterval = 30

    private(set) var phase: Phase
    private(set) var savingID: CarePlanEntry.ID?
    private(set) var saveError: String?
    private(set) var isLoading = false
    private(set) var refreshError: String?
    @ObservationIgnored private var currentRequest: UUID?
    @ObservationIgnored private var lastLoadedAt: Date?
    @ObservationIgnored private var loadedDay: String?

    init(phase: Phase = .loading) {
        self.phase = phase
    }

    func load(
        force: Bool = false, using request: @MainActor (String) async throws -> [CarePlanEntry]
    ) async {
        guard savingID == nil, !Task.isCancelled else { return }
        let today = ClinicDate.dayString(.now)
        if !force, case .loaded = phase, loadedDay == today, let lastLoadedAt,
           Date.now.timeIntervalSince(lastLoadedAt) < Self.freshWindow {
            return
        }
        let previous = phase
        let requestID = UUID()
        currentRequest = requestID
        if case .failed = phase { phase = .loading }
        isLoading = true
        defer {
            if currentRequest == requestID {
                currentRequest = nil
                isLoading = false
            }
        }

        do {
            let entries = try await request(today)
            try Task.checkCancellation()
            guard currentRequest == requestID else { return }
            phase = .loaded(entries)
            lastLoadedAt = .now
            loadedDay = today
            refreshError = nil
            saveError = nil
        } catch is CancellationError {
            if currentRequest == requestID { phase = previous }
        } catch {
            guard currentRequest == requestID else { return }
            if Task.isCancelled {
                phase = previous
            } else if case .loaded = previous {
                if force {
                    refreshError = error.patientMessage("Try refreshing today’s care plan.")
                }
            } else {
                phase = .failed(error.patientMessage("Try loading today’s care plan again."))
            }
        }
    }

    func markTaken(
        _ entry: CarePlanEntry, using request: @MainActor (CarePlanEntry) async throws -> CarePlanEntry
    ) async {
        guard savingID == nil, !isLoading, !Task.isCancelled, case .loaded(var entries) = phase,
              let index = entries.firstIndex(where: { $0.id == entry.id && $0.takenAt == nil }) else { return }
        guard entries[index].date == ClinicDate.dayString(.now) else {
            saveError = "The clinic date has changed. Refresh to see today’s care plan."
            return
        }

        savingID = entry.id
        saveError = nil
        defer { savingID = nil }

        do {
            entries[index] = try await request(entries[index])
            phase = .loaded(entries)
        } catch is CancellationError {
            return
        } catch {
            saveError = error.patientMessage(
                "This dose couldn’t be marked as taken. Refresh your care plan and try again.",
                missing: "This dose is no longer listed. Refresh your care plan."
            )
        }
    }
}
