//
//  LabResultDetailView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 24/11/26.
//

import SwiftUI

struct LabResultDetailView: View {
    @State private var result: LabResult?
    @State private var error: String?
    @State private var loadAttempt = 0
    @State private var download: PrivateDocumentDownload?

    let resultID: UUID
    let actions: MedicalRecordsActions

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let result {
                    report(result)
                } else if let error {
                    ContentUnavailableView {
                        Label("Couldn’t Load Lab Result", systemImage: "exclamationmark.circle")
                    } description: {
                        Text(error)
                    } actions: {
                        Button("Retry") { loadAttempt += 1 }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    LoadingStateView("Loading lab result…")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 38)
                }
            }
            .padding(.horizontal, Theme.contentInset)
            .padding(.vertical, 16)
            .frame(maxWidth: Theme.dashboardWidth)
            .frame(maxWidth: .infinity)
        }
        .background { Theme.roseCanvas.ignoresSafeArea() }
        .navigationTitle("Lab Results")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            if let file = result?.pdf {
                PrimaryActionButton(
                    title: download == nil ? "Download PDF" : "Preparing PDF…",
                    icon: "arrow.down.to.line", isLoading: download != nil
                ) { download = file }
                .disabled(download != nil)
                .padding(.horizontal, Theme.contentInset)
                .padding(.vertical, 10)
                .frame(maxWidth: Theme.dashboardWidth)
                .frame(maxWidth: .infinity)
                .hospitalyActionBar()
            }
        }
        .modifier(PrivateFileExportModifier(file: $download, download: actions.download))
        .task(id: loadAttempt) { await load() }
    }

    @ContentBuilder
    private func report(_ result: LabResult) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(result.title)
                .font(.title.bold())
                .foregroundStyle(Color.themeSurface)
            Label(result.laboratory, systemImage: "mappin")
                .padding(.top, 4)
            Label(
                ClinicDate.label(result.collectedAt, as: .dateTime.day().month(.abbreviated).year().hour().minute()),
                systemImage: "clock"
            )
        }
        .font(.subheadline)
        .foregroundStyle(Color.themeSurface.opacity(0.86))
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            CrimsonHeaderBackdrop()
                .clipShape(.rect(cornerRadius: Theme.cardRadius))
        }

        if let alert = result.alert, !alert.isEmpty {
            callout("Attention Needed", detail: alert, icon: "exclamationmark.triangle.fill", accent: .themeCrimsonInk)
        }

        if result.panels.isEmpty {
            ContentUnavailableView(
                "No Measurements", systemImage: "testtube.2",
                description: Text("Published measurements will appear here.")
            )
        } else {
            ForEach(result.panels.indices, id: \.self) { index in
                panelCard(result.panels[index])
            }
        }

        if let note = result.doctorNote, !note.isEmpty {
            doctorNote(note, author: result.authorName, specialty: result.authorSpecialty)
        }

        if result.pdf == nil {
            Label("No PDF attached to this report.", systemImage: "doc")
                .font(.subheadline)
                .foregroundStyle(Color.themeSecondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .hospitalyPanel(cornerRadius: 16)
        }
    }

    private func panelCard(_ panel: LabResult.Panel) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(panel.name)
                    .font(.title3.bold())
                    .foregroundStyle(Color.themeText)
                if let status = panel.status, !status.isEmpty {
                    Spacer(minLength: 0)
                    statusBadge(status)
                }
            }

            if !panel.measurements.isEmpty {
                Divider()

                VStack(spacing: 10) {
                    ForEach(panel.measurements.indices, id: \.self) { index in
                        if index > panel.measurements.startIndex {
                            Divider()
                        }
                        measurementRow(panel.measurements[index])
                    }
                }
            }

            if let summary = panel.summary, !summary.isEmpty {
                callout("Summary", detail: summary, icon: "text.alignleft", accent: statusColor(panel.status))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .hospitalyPanel()
    }

    private func measurementRow(_ measurement: LabResult.Measurement) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text(measurement.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.themeText)
                if let range = measurement.referenceRange, !range.isEmpty {
                    Text("Reference range \(range)")
                        .font(.caption)
                        .foregroundStyle(Color.themeSecondaryText)
                }
            }

            Spacer(minLength: 0)

            VStack(alignment: .trailing, spacing: 5) {
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(measurement.value)
                        .font(.title3.bold().monospacedDigit())
                        .foregroundStyle(statusColor(measurement.status) == .themeCrimsonInk ? Color.themeCrimsonInk : .themeText)

                    if let unit = measurement.unit, !unit.isEmpty {
                        Text(unit)
                            .font(.caption)
                            .foregroundStyle(Color.themeSecondaryText)
                    }
                }

                if let status = measurement.status, !status.isEmpty {
                    statusBadge(status)
                }
            }
            .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 3)
    }

    private func doctorNote(_ note: String, author: String?, specialty: String?) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Doctor’s Note")
                .font(.headline)
                .foregroundStyle(Color.themeText)

            VStack(alignment: .leading, spacing: 7) {
                if let author {
                    Label(author, systemImage: "person.crop.circle")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.themeText)
                }

                if let specialty {
                    Text(specialty)
                        .font(.caption)
                        .foregroundStyle(Color.themeSecondaryText)
                }

                Text(note)
                    .font(.body)
                    .foregroundStyle(Color.themeSecondaryText)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .hospitalyPanel(cornerRadius: 20)
        }
    }

    private func statusBadge(_ status: String) -> some View {
        let accent = statusColor(status)
        return HStack(spacing: 4) {
            if accent == .themeCrimsonInk {
                Image(systemName: "exclamationmark.triangle")
            }
            Text(status.capitalized)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(accent)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(accent.opacity(0.09), in: Capsule())
    }

    private func statusColor(_ status: String?) -> Color {
        switch status?.lowercased() {
        case "normal": .themeAvailableText
        case "elevated", "high", "low", "critical", "abnormal": .themeCrimsonInk
        default: .themeSecondaryText
        }
    }

    private func callout(_ title: String, detail: String, icon: String, accent: Color) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(Color.themeText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(accent)
        .padding(14)
        .background(accent.opacity(0.08), in: .rect(cornerRadius: 13))
    }

    private func load() async {
        error = nil
        do {
            let report = try await actions.loadLab(resultID)
            try Task.checkCancellation()
            result = report
        } catch where !Task.isCancelled && !(error is CancellationError) {
            self.error = error.patientMessage(
                "Try opening this lab result again.",
                missing: "This lab result is no longer available. Return to Medical Records."
            )
        } catch {
            return
        }
    }
}

#Preview("Lab Result") {
    NavigationStack {
        LabResultDetailView(resultID: LabResult.sample.id, actions: .preview)
    }
    .tint(Color.themePrimary)
}

#Preview("Empty Report") {
    NavigationStack {
        LabResultDetailView(resultID: LabResult.emptySample.id, actions: .previewEmpty)
    }
    .tint(Color.themePrimary)
}
