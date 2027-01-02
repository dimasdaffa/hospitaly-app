//
//  AssistantBookingDraftCardView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 02/01/27.
//

import SwiftUI

struct AssistantBookingDraftCardView: View {
    let draft: AssistantBookingDraft
    let status: AssistantDraftStatus
    let onConfirm: () -> Void
    var onOpenAppointments: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Booking Draft • \(draft.paymentMethod)", systemImage: "banknote")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Color.themeAvailableText)
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(Color.themeAvailableBackground, in: Capsule())

            VStack(alignment: .leading, spacing: 2) {
                Text(draft.doctor.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.themeText)

                Text(draft.doctor.specialty)
                    .font(.caption)
                    .foregroundStyle(Color.themeSecondaryText)
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                Label(draft.scheduleLabel, systemImage: "calendar")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.themeText)

                Label(draft.reason, systemImage: "text.alignleft")
                    .font(.caption)
                    .foregroundStyle(Color.themeSecondaryText)

                if let complaints = draft.complaints?.trimmingCharacters(in: .whitespacesAndNewlines),
                   !complaints.isEmpty
                {
                    Label(complaints, systemImage: "note.text")
                        .font(.caption)
                        .foregroundStyle(Color.themeSecondaryText)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                if let fee = draft.fee {
                    HStack(alignment: .firstTextBaseline) {
                        Text("Consultation Fee")
                            .font(.caption)
                            .foregroundStyle(Color.themeSecondaryText)

                        Spacer(minLength: 8)

                        Text(fee, format: .currency(code: draft.currency).precision(.fractionLength(0)))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.themeText)
                    }
                }

                Text("Pay cash at hospital cashier")
                    .font(.caption2)
                    .foregroundStyle(Color.themeSecondaryText)
            }

            actionFooter
        }
        .padding(12)
        .hospitalyPanel(cornerRadius: 16)
    }

    @ViewBuilder
    private var actionFooter: some View {
        switch status {
        case .pending:
            Button(action: onConfirm) {
                Text("Confirm & Book (Cash)")
                    .font(.footnote.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 38)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.themePrimary)

        case .submitting:
            Button {} label: {
                HStack(spacing: 8) {
                    ProgressView()
                        .controlSize(.small)
                    Text("Confirming Booking…")
                        .font(.footnote.weight(.semibold))
                }
                .frame(maxWidth: .infinity, minHeight: 38)
            }
            .buttonStyle(.borderedProminent)
            .tint(Color.themePrimary)
            .disabled(true)

        case .confirmed(let referenceNumber, let statusTitle):
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.subheadline)
                        .foregroundStyle(Color.themeAvailableText)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(statusTitle)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.themeAvailableText)

                        Text("\(referenceNumber) • Payment: Cash at Hospital")
                            .font(.caption2)
                            .foregroundStyle(Color.themeText)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(Color.themeAvailableBackground, in: .rect(cornerRadius: 12))

                if let onOpenAppointments {
                    Button(action: onOpenAppointments) {
                        Text("View My Appointments")
                            .font(.footnote.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 36)
                    }
                    .buttonStyle(.bordered)
                    .tint(Color.themeCrimsonInk)
                }
            }

        case .failed(let message):
            VStack(alignment: .leading, spacing: 8) {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(Color.themePrimary)

                Button(action: onConfirm) {
                    Text("Confirm & Book (Cash)")
                        .font(.footnote.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 38)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.themePrimary)
            }
        }
    }
}

#Preview("Pending") {
    AssistantBookingDraftCardView(
        draft: .sample,
        status: .pending,
        onConfirm: {}
    )
    .padding()
    .background(Color.themeCanvas.ignoresSafeArea())
}

#Preview("Confirmed") {
    AssistantBookingDraftCardView(
        draft: .sample,
        status: .confirmed(referenceNumber: "REF-44444444", statusTitle: "Pending Approval"),
        onConfirm: {},
        onOpenAppointments: {}
    )
    .padding()
    .background(Color.themeCanvas.ignoresSafeArea())
}

#Preview("Failed") {
    AssistantBookingDraftCardView(
        draft: .sample,
        status: .failed("This slot is no longer available. Ask Care Assistant for another time."),
        onConfirm: {}
    )
    .padding()
    .background(Color.themeCanvas.ignoresSafeArea())
}
