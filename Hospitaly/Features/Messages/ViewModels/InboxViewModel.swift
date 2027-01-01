//
//  InboxViewModel.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 24/11/26.
//

import Foundation
import Observation

@Observable
final class InboxViewModel {
    enum Phase: Equatable {
        case loading, loaded, failed(String)
    }

    private static let freshWindow: TimeInterval = 30

    private(set) var conversations: [Conversation] = []
    private(set) var phase = Phase.loading
    private(set) var isLoading = false
    private(set) var searchResults: [Conversation] = []
    private(set) var searchPhase = Phase.loading
    private(set) var resultQuery = ""
    @ObservationIgnored private var inboxRequestID: UUID?
    @ObservationIgnored private var searchRequestID: UUID?
    @ObservationIgnored private var lastLoadedAt: Date?
    var query = ""

    var searchTerm: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }
    var unreadCount: Int { conversations.reduce(0) { $0 + $1.unreadCount } }

    func load(force: Bool = false, using request: @MainActor (String) async throws -> [Conversation]) async {
        guard !Task.isCancelled else { return }
        if !force, phase == .loaded, let lastLoadedAt,
           Date.now.timeIntervalSince(lastLoadedAt) < Self.freshWindow {
            return
        }
        let id = UUID()
        inboxRequestID = id
        let previous = phase
        let hasLoadedBefore = previous == .loaded
        if !hasLoadedBefore { phase = .loading }
        isLoading = true
        defer {
            if id == inboxRequestID {
                inboxRequestID = nil
                isLoading = false
            }
        }

        do {
            let rows = try await request("")
            try Task.checkCancellation()
            guard id == inboxRequestID else { return }
            conversations = rows
            lastLoadedAt = .now
            phase = .loaded
        } catch is CancellationError {
            if id == inboxRequestID { phase = previous }
        } catch {
            guard id == inboxRequestID else { return }
            if Task.isCancelled {
                phase = previous
            } else if hasLoadedBefore && !force {
                phase = .loaded
            } else {
                phase = .failed(error.patientMessage("Try loading your conversations again."))
            }
        }
    }

    func search(using request: @MainActor (String) async throws -> [Conversation]) async {
        let term = searchTerm
        guard !term.isEmpty, !Task.isCancelled else { return }
        let id = UUID()
        searchRequestID = id
        let previous = resultQuery == term ? searchPhase : .loading
        if resultQuery != term { searchResults = [] }
        resultQuery = term
        searchPhase = .loading

        do {
            try await Task.sleep(for: .milliseconds(300))
            let rows = try await request(term)
            try Task.checkCancellation()
            guard term == searchTerm, id == searchRequestID else { return }
            searchResults = rows
            searchPhase = .loaded
        } catch is CancellationError {
            if term == searchTerm, id == searchRequestID { searchPhase = previous }
        } catch {
            guard term == searchTerm, id == searchRequestID else { return }
            searchPhase = Task.isCancelled ? previous : .failed(error.patientMessage(
                "Try your search again.",
                rejected: "Try a shorter or different search term."
            ))
        }
    }
}
