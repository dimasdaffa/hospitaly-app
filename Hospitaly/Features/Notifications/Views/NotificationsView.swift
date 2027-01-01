//
//  NotificationsView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import Foundation
import SwiftUI

struct NotificationsView: View {
    @Environment(\.dismiss) private var dismiss

    let viewModel: NotificationsViewModel
    let loadNotifications: @MainActor () async throws -> [PatientNotification]
    let markNotificationRead: @MainActor (UUID) async throws -> Void

    var onOpenAppointment: ((UUID) -> Void)? = nil

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) {
                summary
                stateContent

                ForEach(viewModel.notifications) { notification in
                    row(notification)
                }
            }
            .padding(Theme.contentInset)
            .frame(maxWidth: Theme.dashboardWidth)
            .frame(maxWidth: .infinity)
        }
        .pullToRefresh(isEnabled: !viewModel.isLoading && viewModel.markingReadID == nil) {
            await viewModel.load(force: true, using: loadNotifications)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            if let error = viewModel.readError {
                markReadError(error)
            }
        }
        .background { Theme.roseCanvas.ignoresSafeArea() }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Close") { dismiss() }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Refresh", systemImage: "arrow.clockwise", action: reload)
                    .disabled(viewModel.isLoading || viewModel.markingReadID != nil)
            }
        }
        .task { await viewModel.load(using: loadNotifications) }
    }

    private var summary: some View {
        let unread = viewModel.notifications.filter(\.isUnread).count

        return VStack(alignment: .leading, spacing: 8) {
            Label("Appointment Updates", systemImage: "bell")
                .font(.title2.bold())

            if !viewModel.notifications.isEmpty {
                Text("\(unread) unread")
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.themeSurface.opacity(0.16), in: Capsule())
            }
        }
        .foregroundStyle(Color.themeSurface)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            CrimsonHeaderBackdrop()
                .clipShape(.rect(cornerRadius: Theme.cardRadius))
        }
    }

    private func markReadError(_ message: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("Couldn’t Mark as Read", systemImage: "exclamationmark.circle.fill")
                .fontWeight(.semibold)
            Text(message)
        }
        .font(.footnote)
        .foregroundStyle(Color.themeCrimsonInk)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.themeGlassRose, in: .rect(cornerRadius: 14))
        .padding(.horizontal, Theme.contentInset)
        .padding(.top, 8)
        .frame(maxWidth: Theme.dashboardWidth)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var stateContent: some View {
        switch viewModel.phase {
        case .idle, .loading:
            LoadingStateView(viewModel.notifications.isEmpty ? "Loading notifications…" : "Refreshing notifications…")
                .frame(maxWidth: .infinity)
                .padding(.vertical, viewModel.notifications.isEmpty ? 40 : 6)
        case .loaded:
            if viewModel.isLoading {
                LoadingStateView("Refreshing notifications…")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
            }
            if viewModel.notifications.isEmpty {
                ContentUnavailableView(
                    "No Notifications", systemImage: "bell",
                    description: Text("Appointment approvals and cancellation updates will appear here.")
                )
            }
        case .failed(let message):
            if !viewModel.notifications.isEmpty {
                RefreshFailureView(message: message, onRetry: reload)
                    .disabled(viewModel.markingReadID != nil)
            } else {
                ContentUnavailableView {
                    Label("Couldn’t Load Notifications", systemImage: "exclamationmark.circle")
                } description: {
                    Text(message)
                } actions: {
                    Button("Retry", action: reload)
                        .buttonStyle(.borderedProminent)
                        .disabled(viewModel.markingReadID != nil)
                }
            }
        }
    }

    private func row(_ notification: PatientNotification) -> some View {
        let display = presentation(for: notification.type)

        return Button {
            Task {
                if notification.isUnread {
                    await viewModel.markRead(notification.id, using: markNotificationRead)
                }
                onOpenAppointment?(notification.appointmentId)
            }
        } label: {
            HStack(alignment: .center, spacing: 12) {
                Image(systemName: display.symbol)
                    .font(.headline)
                    .foregroundStyle(display.accent)
                    .frame(width: 44, height: 44)
                    .background(display.accent.opacity(0.10), in: .rect(cornerRadius: 14))

                VStack(alignment: .leading, spacing: 5) {
                    Text(display.title)
                        .font(.headline)
                        .foregroundStyle(Color.themeText)

                    Text(display.message)
                        .font(.subheadline)
                        .foregroundStyle(Color.themeSecondaryText)

                    if let date = notification.createdAt {
                        Text(ClinicDate.label(date, as: .dateTime.month(.abbreviated).day().hour().minute()))
                            .font(.caption)
                            .foregroundStyle(Color.themeSecondaryText)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                if viewModel.markingReadID == notification.id {
                    LoadingStateView()
                } else {
                    if notification.isUnread {
                        Circle()
                            .fill(Color.themePrimary)
                            .frame(width: 8, height: 8)
                    }

                    if onOpenAppointment != nil {
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color.themeSecondaryText)
                    }
                }
            }
            .padding(16)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .hospitalyPanel()
        .disabled(viewModel.isLoading || viewModel.markingReadID != nil)
    }

    private func presentation(
        for type: String
    ) -> (title: LocalizedStringKey, message: LocalizedStringKey, symbol: String, accent: Color) {
        switch type {
        case "approved":
            ("Appointment approved", "Your visit is confirmed. Check the time in My Appointments.", "checkmark.circle", .themeAvailableText)
        case "rejected":
            ("Appointment declined", "Open My Appointments to review the request status.", "xmark.circle", .themeCrimsonInk)
        case "cancelled":
            ("Appointment cancelled", "The hospital approved your cancellation request.", "calendar.badge.minus", .themeCrimsonInk)
        case "cancellation_declined":
            ("Cancellation declined", "The hospital declined your cancellation request. Check your visit status in My Appointments.", "exclamationmark.circle", .themePendingText)
        default:
            ("Appointment update", "Open My Appointments for the current status.", "bell", .themeSecondaryText)
        }
    }

    private func reload() {
        Task { await viewModel.load(force: true, using: loadNotifications) }
    }
}

#Preview("Appointment Updates") {
    @Previewable @State var viewModel = NotificationsViewModel()
    @Previewable @State var updates: [PatientNotification] = [
        .sample,
        PatientNotification(
            id: UUID(), appointmentId: UUID(), type: "cancellation_declined",
            createdAt: .now.addingTimeInterval(-3_600), readAt: nil
        ),
        PatientNotification(
            id: UUID(), appointmentId: UUID(), type: "cancelled",
            createdAt: .now.addingTimeInterval(-86_400), readAt: .now
        )
    ]

    NavigationStack {
        NotificationsView(
            viewModel: viewModel,
            loadNotifications: { updates },
            markNotificationRead: { id in
                if let index = updates.firstIndex(where: { $0.id == id }) {
                    updates[index].readAt = .now
                }
            }
        )
    }
}

#Preview("Empty Notifications") {
    NavigationStack {
        NotificationsView(
            viewModel: NotificationsViewModel(),
            loadNotifications: { [] },
            markNotificationRead: { _ in }
        )
    }
}

#Preview("Request Failed") {
    NavigationStack {
        NotificationsView(
            viewModel: NotificationsViewModel(),
            loadNotifications: { throw APIError.connectionFailed },
            markNotificationRead: { _ in }
        )
    }
}
