//
//  AssistantDoctorCardView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import SwiftUI

struct AssistantDoctorCardView: View {
    let doctor: AssistantRecommendedDoctor
    let onSelect: (AssistantRecommendedDoctor) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "stethoscope")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.themeCrimsonInk)
                    .frame(width: 38, height: 38)
                    .background(Color.themeGlassRose, in: .rect(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 3) {
                    Text(doctor.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.themeText)

                    Text(doctor.specialty)
                        .font(.caption)
                        .foregroundStyle(Color.themeSecondaryText)

                    HStack(spacing: 8) {
                        Label(doctor.rating.formatted(.number.precision(.fractionLength(1))), systemImage: "star.fill")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color.themePendingText)

                        Text("• \(doctor.experience) yrs exp")
                            .font(.caption2)
                            .foregroundStyle(Color.themeSecondaryText)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 8) {
                if let next = doctor.nextAvailableLabel {
                    Label(next, systemImage: "clock")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.themeAvailableText)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.themeAvailableBackground, in: Capsule())
                }

                Spacer(minLength: 4)

                if let fee = doctor.fee {
                    Text(fee, format: .currency(code: doctor.currency).precision(.fractionLength(0)))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.themeText)
                }
            }

            Button {
                onSelect(doctor)
            } label: {
                Text("View Profile & Book")
                    .font(.footnote.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.themePrimary)
        }
        .padding(12)
        .hospitalyPanel(cornerRadius: 16)
    }
}

#Preview("Recommended Doctor Card") {
    AssistantDoctorCardView(doctor: .sampleCardiology, onSelect: { _ in })
        .padding()
        .background(Color.themeCanvas.ignoresSafeArea())
}
