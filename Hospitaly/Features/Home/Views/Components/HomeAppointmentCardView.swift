//
//  HomeAppointmentCardView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import Foundation
import SwiftUI

struct HomeAppointmentCardView: View {
    let appointment: Appointment
    let onDetails: () -> Void

    var body: some View {
        Button(action: onDetails) {
            VStack(spacing: 10) {
                HStack(spacing: 12) {
                    provider
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.themeSurface)
                }
                .padding(.horizontal, 14)
                .padding(.top, 13)

                schedule
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(Color.themeGlassCanvas, in: .rect(cornerRadius: 17))
                    .padding([.horizontal, .bottom], 9)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .hospitalyGlassSurface(in: RoundedRectangle(cornerRadius: Theme.cardRadius), tone: .crimson)
    }

    private var provider: some View {
        HStack(spacing: 10) {
            DoctorAvatarView(doctor: appointment.doctor, size: 46, showsAvailability: false)

            VStack(alignment: .leading, spacing: 3) {
                Text(appointment.doctor.name)
                    .font(.headline)
                    .foregroundStyle(Color.themeSurface)

                if !appointment.doctor.specialty.isEmpty {
                    Text(appointment.doctor.specialty)
                        .font(.caption)
                        .foregroundStyle(Color.themeSurface.opacity(0.85))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var schedule: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                visitDate
                visitTime
                Spacer(minLength: 0)
                AppointmentStatusBadge(status: appointment.status)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    visitDate
                    visitTime
                }
                AppointmentStatusBadge(status: appointment.status)
            }

            VStack(alignment: .leading, spacing: 6) {
                visitDate
                visitTime
                AppointmentStatusBadge(status: appointment.status)
            }
        }
    }

    private var visitDate: some View {
        scheduleFact(
            ClinicDate.label(appointment.slot.start, as: .dateTime.weekday(.abbreviated).month(.abbreviated).day()),
            symbol: "calendar"
        )
    }

    private var visitTime: some View {
        scheduleFact(appointment.slot.timeLabel, symbol: "clock")
    }

    private func scheduleFact(_ title: String, symbol: String) -> some View {
        Label {
            Text(title)
                .foregroundStyle(Color.themeText)
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(Color.themeCrimsonInk)
        }
        .font(.footnote.weight(.semibold))
    }
}

#Preview {
    HomeAppointmentCardView(appointment: .sample, onDetails: {})
        .padding()
        .background(Theme.crimsonGradient)
}

#Preview("Cancellation Requested") {
    let sample = Appointment.sample
    let appointment = Appointment(
        doctor: sample.doctor, slot: sample.slot, reason: sample.reason,
        complaints: sample.complaints, status: .cancellationRequested
    )

    HomeAppointmentCardView(appointment: appointment, onDetails: {})
        .padding()
        .frame(width: 375)
        .background(Theme.crimsonGradient)
}
