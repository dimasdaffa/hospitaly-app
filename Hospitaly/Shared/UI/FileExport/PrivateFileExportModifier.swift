//
//  PrivateFileExportModifier.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 24/11/26.
//

import SwiftUI
import UniformTypeIdentifiers

struct PrivateFileExportModifier: ViewModifier {
    @Binding var file: PrivateDocumentDownload?
    let download: @MainActor (PrivateDocumentDownload) async throws -> Data

    @State private var isExporting = false
    @State private var document: PrivateExportDocument?
    @State private var exportName: String?
    @State private var exportType: UTType?
    @State private var errorMessage = ""
    @State private var showsError = false

    func body(content: Content) -> some View {
        content
            .task(id: file) { await prepareExport() }
            .fileExporter(
                isPresented: $isExporting, document: document, contentType: exportType,
                defaultFilename: exportName,
                onCompletion: { result in
                    document = nil
                    if case .failure(let error) = result { showError(error.patientMessage(
                        "The file couldn’t be saved. Try again and choose a different location in Files."
                    )) }
                },
                onCancellation: { document = nil }
            )
            .alert("File Unavailable", isPresented: $showsError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
    }

    private func prepareExport() async {
        guard let file else { return }
        guard let type = PrivateExportDocument.writableContentTypes.first(where: { $0.preferredMIMEType == file.mediaType }) else {
            self.file = nil
            showError("This file format is unavailable.")
            return
        }

        do {
            let data = try await download(file)
            try Task.checkCancellation()
            document = PrivateExportDocument(bytes: data)

            let filename = file.exportName
            let suffix = type.preferredFilenameExtension
            exportName = (filename as NSString).pathExtension.lowercased() == suffix
                ? (filename as NSString).deletingPathExtension : filename
            exportType = type
            isExporting = true
            self.file = nil
        } catch where !Task.isCancelled && !(error is CancellationError) {
            self.file = nil
            showError(error.patientMessage(
                "The file couldn’t be downloaded. Try again.",
                missing: "This file is no longer available for download."
            ))
        } catch {
            return
        }
    }

    private func showError(_ message: String) {
        errorMessage = message
        showsError = true
    }
}

#Preview("File Download Error") {
    @Previewable @State var file: PrivateDocumentDownload?

    Button("Download PDF") {
        file = PrivateDocumentDownload(source: .lab(UUID()), name: "Demo Lab Report", mediaType: "application/pdf")
    }
    .modifier(PrivateFileExportModifier(file: $file, download: { _ in throw APIError.connectionFailed }))
}
