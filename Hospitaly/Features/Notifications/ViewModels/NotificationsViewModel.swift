//
//  NotificationsViewModel.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import Foundation
import Observation

@Observable
final class NotificationsViewModel {
    enum Phase: Equatable {
        case idle
        case loading
        case loaded
        case failed(String)
    }

    private static let freshWindow: TimeInterval = 30

    private(set) var notifications: [PatientNotification] = []
    private(set) var phase: Phase = .idle
    private(set) var isLoading = false
    private(set) var markingReadID: UUID?
    private(set) var readError: String?
    @ObservationIgnored private var lastLoadedAt: Date?

    var hasUnread: Bool {
        notifications.contains(where: \.isUnread)
    }

    func load(
        force: Bool = false, using request: @MainActor () async throws -> [PatientNotification]
    ) async {
        guard !isLoading, markingReadID == nil, !Task.isCancelled else { return }
        if !force, phase == .loaded, let lastLoadedAt,
           Date.now.timeIntervalSince(lastLoadedAt) < Self.freshWindow {
            return
        }
        let previous = phase
        let hasLoadedBefore = previous == .loaded
        if !hasLoadedBefore { phase = .loading }
        isLoading = true
        readError = nil
        defer { isLoading = false }

        do {
            let result = try await request()
            try Task.checkCancellation()
            notifications = result
            lastLoadedAt = .now
            phase = .loaded
        } catch is CancellationError {
            phase = previous
        } catch {
            if Task.isCancelled {
                phase = previous
            } else if hasLoadedBefore && !force {
                phase = .loaded
            } else {
                phase = .failed(error.patientMessage("Try loading your appointment notifications again."))
            }
        }
    }

    func markRead(_ id: UUID, using request: @MainActor (UUID) async throws -> Void) async {
        guard !isLoading, markingReadID == nil, !Task.isCancelled,
              let index = notifications.firstIndex(where: { $0.id == id && $0.isUnread }) else { return }
        markingReadID = id
        readError = nil
        defer { markingReadID = nil }

        do {
            try await request(id)
            notifications[index].readAt = .now
        } catch is CancellationError {
            return
        } catch {
            readError = error.patientMessage("This notification couldn’t be marked as read. Refresh Notifications and try again.")
        }
    }
}
