//
//  DoctorListView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import Foundation
import SwiftUI

struct DoctorListView: View {
    struct SearchRequest: Equatable {
        let id = UUID()
        let query: String
    }

    private struct DirectoryRequest: Equatable {
        let page: Int
        let filters: DoctorDirectoryFilters
        let attempt: Int
    }

    @FocusState private var isSearchFocused: Bool
    @State private var viewModel = DoctorListViewModel()
    @State private var availabilityRevision = 0
    @State private var isPullRefreshing = false

    @Binding var path: [DoctorRoute]
    @Binding var demoAppointments: [Appointment]
    let loadDirectory: @MainActor (Int, DoctorDirectoryFilters) async throws -> DoctorDirectoryPage
    var loadDoctorDetails: (@MainActor (String, ClosedRange<Date>) async throws -> DoctorDetailData)? = nil
    var setFavorite: (@MainActor (String, Bool) async throws -> Void)? = nil
    var loadAppointments: (@MainActor () async throws -> [Appointment])? = nil
    var bookAppointment: (@MainActor (BookingRequest, Doctor) async throws -> Appointment)? = nil
    var appointmentManagement: AppointmentManagement? = nil
    var onChat: ((Doctor) -> Void)? = nil
    var searchRequest: SearchRequest? = nil

    var body: some View {
        NavigationStack(path: $path) {
            directory
                .navigationTitle("Our Specialists")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("My Appointments", systemImage: "calendar.badge.clock") {
                            path.append(.appointments(seed: nil))
                        }
                        .labelStyle(.iconOnly)
                    }
                }
                .navigationDestination(for: DoctorRoute.self, destination: destination)
        }
        .tint(Color.themePrimary)
        .onChange(of: searchRequest, initial: true) { _, request in
            guard let request else { return }
            viewModel.resetFilters()
            viewModel.searchText = request.query
        }
        .task(id: DirectoryRequest(page: viewModel.page, filters: viewModel.filters, attempt: viewModel.loadAttempt)) {
            await viewModel.load(debouncingSearch: true, using: loadDirectory)
        }
        .alert("Couldn’t Update Favorite", item: $viewModel.favoriteError) { _ in
            Button("OK", role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }

    @ContentBuilder
    private func destination(_ route: DoctorRoute) -> some View {
        switch route {
        case .detail(let doctor):
            DoctorDetailView(
                doctor: doctor, appointments: demoAppointments, loadDetails: loadDoctorDetails, onChat: onChat
            ) {
                updatedDoctor, slot in
                path.append(.booking(updatedDoctor, slot))
            }
            .id(availabilityRevision)
        case .booking(let doctor, let slot):
            bookingForm(doctor: doctor, slot: slot)
        case .confirmation(let appointment):
            BookingConfirmationView(
                appointment: appointment,
                onViewAppointments: { path = [.appointments(seed: appointment)] },
                onBackToDoctors: { path.removeAll() }
            )
        case .appointments(let seed, let presentation):
            MyAppointmentsView(
                appointments: loadAppointments == nil ? demoAppointments : (seed.map { [$0] } ?? []),
                loadAppointments: loadAppointments,
                management: appointmentManagement, presenting: presentation
            )
        }
    }

    private var directory: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    DoctorSearchBar(
                        searchFocus: $isSearchFocused, searchText: $viewModel.searchText,
                        favoritesOnly: $viewModel.favoritesOnly,
                        availableOnly: $viewModel.availableOnly
                    )
                    .padding(.horizontal, Theme.contentInset)

                    DoctorSpecialtyFilters(
                        specialties: viewModel.specialties,
                        selection: $viewModel.selectedSpecialty
                    )

                    directoryContent
                        .padding(.horizontal, Theme.contentInset)

                    if viewModel.pageCount > 1 {
                        pagination
                            .padding(.horizontal, Theme.contentInset)
                    }
                }
                .id("directory-top")
                .frame(maxWidth: Theme.dashboardWidth)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .pullToRefresh(isEnabled: !viewModel.isLoading) {
                isPullRefreshing = true
                defer { isPullRefreshing = false }
                await viewModel.load(force: true, using: loadDirectory)
            }
            .hospitalyKeyboardBackground($isSearchFocused)
            .onChange(of: viewModel.page) {
                scroll.scrollTo("directory-top", anchor: .top)
            }
        }
    }

    @ViewBuilder
    private var directoryContent: some View {
        if isPullRefreshing && viewModel.phase != .loading {
            LoadingStateView("Refreshing doctors…")
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        }

        switch viewModel.phase {
        case .loading:
            LoadingStateView(viewModel.doctors.isEmpty ? "Loading doctors…" : "Refreshing doctors…")
                .frame(maxWidth: .infinity)
                .padding(.vertical, viewModel.doctors.isEmpty ? 48 : 6)
        case .failed(let message):
            if viewModel.doctors.isEmpty {
                ContentUnavailableView {
                    Label("Couldn’t Load Doctors", systemImage: "exclamationmark.circle")
                } description: {
                    Text(message)
                } actions: {
                    Button("Retry", action: viewModel.retry)
                        .buttonStyle(.borderedProminent)
                }
            } else {
                RefreshFailureView(message: message, onRetry: viewModel.retry)
            }
        case .loaded:
            EmptyView()
        }

        if !viewModel.doctors.isEmpty || viewModel.phase == .loaded {
            directoryResults
        }
    }

    @ViewBuilder
    private var directoryResults: some View {
        let doctors = viewModel.doctors
        let filters = viewModel.filters
        let hasFilters = !filters.search.isEmpty || filters.specialty != nil || filters.favoritesOnly || filters.availableOnly

        if doctors.isEmpty && !hasFilters {
            ContentUnavailableView {
                Label("No Doctors Listed", systemImage: "stethoscope")
            } description: {
                Text("The clinic hasn’t added any doctors yet.")
            } actions: {
                Button("Refresh", action: viewModel.retry)
                    .buttonStyle(.bordered)
            }
        } else if doctors.isEmpty {
            ContentUnavailableView {
                Label("No Matching Doctors", systemImage: "magnifyingglass")
            } description: {
                Text("Try a different search or clear your filters.")
            } actions: {
                Button("Clear Filters", action: viewModel.resetFilters)
                    .buttonStyle(.bordered)
            }
        } else {
            LazyVStack(alignment: .leading, spacing: 14) {
                Text(viewModel.total == 1 ? "1 specialist" : "\(viewModel.total) specialists")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.themeSecondaryText)

                ForEach(doctors) { doctor in
                    DoctorCardView(
                        doctor: doctor,
                        isFavorite: viewModel.favoriteDoctorIDs.contains(doctor.id),
                        isSavingFavorite: viewModel.savingFavoriteIDs.contains(doctor.id),
                        isFavoriteDisabled: viewModel.isLoading,
                        onFavorite: {
                            Task { await viewModel.toggleFavorite(doctor.id, using: setFavorite) }
                        }
                    )
                }
            }
        }
    }

    private var pagination: some View {
        HStack {
            Button("Previous", systemImage: "chevron.left") {
                viewModel.selectPage(viewModel.page - 1)
            }
            .labelStyle(.iconOnly)
            .disabled(viewModel.page == 1)

            Text("Page \(viewModel.page) of \(viewModel.pageCount)")
                .font(.footnote.weight(.medium))
                .foregroundStyle(Color.themeSecondaryText)
                .frame(maxWidth: .infinity)

            Button("Next", systemImage: "chevron.right") {
                viewModel.selectPage(viewModel.page + 1)
            }
            .labelStyle(.iconOnly)
            .disabled(viewModel.page == viewModel.pageCount)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
        .disabled(viewModel.isLoading)
    }

    private func bookingForm(doctor: Doctor, slot: AppointmentSlot) -> BookingFormView {
        BookingFormView(
            doctor: doctor,
            slot: slot,
            submitBooking: { booking in try await submit(booking, doctor: doctor, slot: slot) },
            onBooked: { appointment in
                guard path.last == .booking(doctor, slot) else { return }
                path = [.confirmation(appointment)]
            },
            onChooseAnotherTime: {
                guard path.last == .booking(doctor, slot) else { return }
                availabilityRevision += 1
                path.removeLast()
            }
        )
    }

    private func submit(_ booking: BookingRequest, doctor: Doctor, slot: AppointmentSlot) async throws -> Appointment {
        if doctor.usesDemoSchedule {
            let appointment = Appointment(
                doctor: doctor, slot: slot, reason: booking.reason, complaints: booking.complaints ?? ""
            )
            demoAppointments.append(appointment)
            return appointment
        }

        guard let bookAppointment else { throw APIError.invalidConfiguration }
        return try await bookAppointment(booking, doctor)
    }
}

#Preview("Directory") {
    @Previewable @State var path: [DoctorRoute] = []
    @Previewable @State var appointments = Appointment.samples
    DoctorListView(path: $path, demoAppointments: $appointments, loadDirectory: { page, filters in
        DoctorDirectoryPage.filtering(Doctor.samples, page: page, filters: filters)
    })
}

#Preview("Empty Directory") {
    @Previewable @State var path: [DoctorRoute] = []
    DoctorListView(path: $path, demoAppointments: .constant([]), loadDirectory: { _, _ in .init(doctors: [], total: 0, specialties: []) })
}

#Preview("Request Failed") {
    @Previewable @State var path: [DoctorRoute] = []
    DoctorListView(path: $path, demoAppointments: .constant([]), loadDirectory: { _, _ in throw APIError.connectionFailed })
}
