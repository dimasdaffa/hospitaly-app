//
//  BiometricOptInSheet.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import SwiftUI

struct BiometricOptInSheet: View {
    let biometric: BiometricKind
    var isEnabling = false
    var errorMessage: String? = nil
    let onEnable: () -> Void
    let onNotNow: () -> Void

    private var enableButtonTitle: LocalizedStringKey {
        isEnabling ? "Enabling…" : "Enable \(biometric.displayName)"
    }

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: biometric.symbolName)
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(Color.themeCrimsonInk)
                .frame(width: 72, height: 72)
                .background(Color.themeGlassRose, in: .rect(cornerRadius: 20))
                .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text("Unlock faster with \(biometric.displayName)?")
                    .font(.title2.bold())
                    .foregroundStyle(Color.themeText)
                    .multilineTextAlignment(.center)

                Text("Use \(biometric.displayName) or your device passcode when opening Hospitaly. You can change this anytime in Profile → Security.")
                    .font(.subheadline)
                    .foregroundStyle(Color.themeSecondaryText)
                    .multilineTextAlignment(.center)
            }

            if let errorMessage {
                Label(errorMessage, systemImage: "exclamationmark.circle")
                    .font(.footnote)
                    .foregroundStyle(Color.themeCrimsonInk)
                    .multilineTextAlignment(.center)
            }

            VStack(spacing: 8) {
                PrimaryActionButton(
                    title: enableButtonTitle,
                    icon: biometric.symbolName,
                    cornerRadius: 27,
                    isLoading: isEnabling,
                    action: enable
                )

                Button("Not Now", action: skip)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.themeSecondaryText)
                    .frame(minHeight: 44)
                    .disabled(isEnabling)
            }
        }
        .padding(Theme.contentInset)
        .frame(maxWidth: Theme.dashboardWidth)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { Theme.roseCanvas.ignoresSafeArea() }
        .environment(\.colorScheme, .light)
        .tint(Color.themePrimary)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }

    private func enable() {
        onEnable()
    }

    private func skip() {
        onNotNow()
    }
}

#Preview("Face ID Prompt") {
    BiometricOptInSheet(biometric: .faceID, onEnable: {}, onNotNow: {})
}

#Preview("Touch ID Prompt") {
    BiometricOptInSheet(biometric: .touchID, onEnable: {}, onNotNow: {})
}

#Preview("Error State") {
    BiometricOptInSheet(
        biometric: .faceID,
        errorMessage: "Couldn’t enable Face ID right now. You can turn it on later in Profile → Security.",
        onEnable: {},
        onNotNow: {}
    )
}
