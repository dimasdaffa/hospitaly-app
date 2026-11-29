//
//  DoctorCardView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import SwiftUI

struct DoctorCardView: View {
    let doctor: Doctor
    let isFavorite: Bool
    var isSavingFavorite = false
    var isFavoriteDisabled = false
    let onFavorite: () -> Void

    var body: some View {
        NavigationLink(value: DoctorRoute.detail(doctor)) {
            cardContent
                .padding(14)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .topTrailing) {
            favoriteButton.padding(14)
        }
        .hospitalyPanel()
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                DoctorAvatarView(doctor: doctor, size: 72, height: 80, showsAvailability: false)

                VStack(alignment: .leading, spacing: 5) {
                    Text(doctor.name)
                        .font(.headline)
                        .foregroundStyle(Color.themeText)

                    Text(doctor.specialty)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.themeCrimsonInk)

                    if !doctor.hospital.isEmpty {
                        Label(doctor.hospital, systemImage: "mappin")
                            .font(.caption)
                            .foregroundStyle(Color.themeSecondaryText)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.trailing, 56)

            DoctorCardMetricsView(doctor: doctor)

            Divider()

            availabilityRow
        }
    }

    private var favoriteButton: some View {
        Button(action: onFavorite) {
            Group {
                if isSavingFavorite {
                    LoadingStateView()
                } else {
                    Label(
                        isFavorite ? "Remove Favorite" : "Add Favorite",
                        systemImage: isFavorite ? "heart.fill" : "heart"
                    )
                    .labelStyle(.iconOnly)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(isFavorite ? Color.themeCrimsonInk : Color.themeSecondaryText)
                }
            }
            .frame(width: 44, height: 44)
            .background(Color.themeGlassRose.opacity(0.60), in: Circle())
        }
        .buttonStyle(.plain)
        .disabled(isSavingFavorite || isFavoriteDisabled)
    }

    private var availabilityRow: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Label(
                    doctor.isAvailable ? "Next available" : "Availability",
                    systemImage: doctor.isAvailable ? "calendar.badge.clock" : "calendar"
                )
                .font(.caption)
                .foregroundStyle(Color.themeCrimsonInk)

                Text(doctor.nextAvailable ?? (doctor.usesDemoSchedule ? "Full Today" : "No upcoming slots"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.themeText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.themeSecondaryText)
        }
    }
}

#Preview {
    NavigationStack {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(Doctor.samples) { doctor in
                    DoctorCardView(doctor: doctor, isFavorite: false, onFavorite: {})
                }
            }
            .padding()
        }
        .background(Theme.roseCanvas)
        .navigationDestination(for: DoctorRoute.self) { route in
            if case .detail(let doctor) = route {
                Text(doctor.name)
            }
        }
    }
}
