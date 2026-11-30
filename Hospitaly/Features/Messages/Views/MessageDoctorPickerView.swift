//
//  MessageDoctorPickerView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 24/11/26.
//

import SwiftUI

struct MessageDoctorPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isSearchFocused: Bool
    @State private var peers: [MessagePeer] = []
    @State private var phase = InboxViewModel.Phase.loading
    @State private var query = ""
    @State private var retry = 0

    let loadDoctors: @MainActor () async throws -> [Doctor]
    let patientID: UUID
    let onSelect: (MessagePeer) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                content
            }
            .padding(Theme.contentInset)
            .frame(maxWidth: Theme.dashboardWidth)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .hospitalyKeyboardBackground($isSearchFocused)
        .navigationTitle("New Message")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(
            text: $query, placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Search doctor or specialty"
        )
        .searchFocused($isSearchFocused)
        .autocorrectionDisabled()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
        }
        .task(id: retry) { await load() }
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .loading:
            LoadingStateView("Loading doctors…")
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
        case .failed(let message):
            ContentUnavailableView {
                Label("Couldn’t Load Doctors", systemImage: "exclamationmark.circle")
            } description: {
                Text(message)
            } actions: {
                Button("Retry") { retry += 1 }
                    .buttonStyle(.borderedProminent)
            }
        case .loaded:
            results
        }
    }

    @ContentBuilder
    private var results: some View {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let matches = peers.filter { peer in
            term.isEmpty || peer.name.localizedStandardContains(term) ||
                (peer.specialty?.localizedStandardContains(term) ?? false)
        }

        if peers.isEmpty {
            ContentUnavailableView(
                "No Doctors Available for Messaging", systemImage: "stethoscope",
                description: Text("Doctors with a linked account will appear here.")
            )
        } else if matches.isEmpty {
            ContentUnavailableView.search(text: term)
        } else {
            Text("Choose a Doctor")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.themeSecondaryText)

            ForEach(matches) { peer in
                doctorRow(peer)
            }
        }
    }

    private func doctorRow(_ peer: MessagePeer) -> some View {
        Button {
            onSelect(peer)
        } label: {
            HStack(spacing: 12) {
                MessageAvatar(peer: peer, size: 46)

                VStack(alignment: .leading, spacing: 4) {
                    Text(peer.name)
                        .font(.headline)
                        .foregroundStyle(Color.themeText)

                    if let specialty = peer.specialty, !specialty.isEmpty {
                        Text(specialty)
                            .font(.subheadline)
                            .foregroundStyle(Color.themeSecondaryText)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.themeSecondaryText)
            }
            .padding(14)
            .hospitalyPanel(cornerRadius: 20)
            .contentShape(.rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }

    private func load() async {
        phase = .loading
        do {
            let doctors = try await loadDoctors()
            try Task.checkCancellation()
            var seen: Set<UUID> = [patientID]
            peers = doctors.compactMap(MessagePeer.init(doctor:)).filter { seen.insert($0.id).inserted }
            phase = .loaded
        } catch where !Task.isCancelled && !(error is CancellationError) {
            phase = .failed(error.patientMessage("Try loading doctors for messaging again."))
        } catch {
            return
        }
    }
}

#Preview("Choose a Doctor") {
    NavigationStack {
        MessageDoctorPickerView(loadDoctors: { [.messageSample] }, patientID: MessagePeer.samplePatientID, onSelect: { _ in })
    }
}

#Preview("No Doctors") {
    NavigationStack {
        MessageDoctorPickerView(loadDoctors: { [] }, patientID: MessagePeer.samplePatientID, onSelect: { _ in })
    }
}

#Preview("Request Failed") {
    NavigationStack {
        MessageDoctorPickerView(
            loadDoctors: { throw APIError.connectionFailed },
            patientID: MessagePeer.samplePatientID,
            onSelect: { _ in }
        )
    }
}
