//
//  AssistantCancellationDraftCardView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 02/01/27.
//

import SwiftUI

struct AssistantCancellationDraftCardView: View {
    let draft: AssistantCancellationDraft
    let status: AssistantDraftStatus
    let onConfirm: () -> Void
    var onOpenAppointments: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Label("Cancellation Request", systemImage: "calendar.badge.minus")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(Color.themePendingText)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Color.themePendingBackground, in: Capsule())

                Spacer(minLength: 4)

                Text(draft.referenceNumber)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.themeCrimsonInk)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(draft.doctorName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.themeText)

                if !draft.specialty.isEmpty {
                    Text(draft.specialty)
                        .font(.caption)
                        .foregroundStyle(Color.themeSecondaryText)
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                Label(draft.scheduleLabel, systemImage: "calendar")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color.themeText)

                Label(draft.reason, systemImage: "text.alignleft")
                    .font(.caption)
                    .foregroundStyle(Color.themeSecondaryText)

                if let note = draft.note?.trimmingCharacters(in: .whitespacesAndNewlines),
                   !note.isEmpty
                {
                    Label(note, systemImage: "note.text")
                        .font(.caption)
                        .foregroundStyle(Color.themeSecondaryText)
                }
            }

            Text("Cancellation requires admin review before your slot is released.")
                .font(.caption2)
                .foregroundStyle(Color.themeSecondaryText)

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
                Text("Confirm Cancellation")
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
                    Text("Submitting Request…")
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

                        Text(referenceNumber)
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
                    Text("Confirm Cancellation")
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
    AssistantCancellationDraftCardView(
        draft: .sample,
        status: .pending,
        onConfirm: {}
    )
    .padding()
    .background(Color.themeCanvas.ignoresSafeArea())
}

#Preview("Confirmed") {
    AssistantCancellationDraftCardView(
        draft: .sample,
        status: .confirmed(referenceNumber: "REF-33333333", statusTitle: "Cancellation Requested"),
        onConfirm: {},
        onOpenAppointments: {}
    )
    .padding()
    .background(Color.themeCanvas.ignoresSafeArea())
}

#Preview("Failed") {
    AssistantCancellationDraftCardView(
        draft: .sample,
        status: .failed("This appointment can no longer be cancelled because its status has changed."),
        onConfirm: {}
    )
    .padding()
    .background(Color.themeCanvas.ignoresSafeArea())
}
