//
//  SecuritySettingsView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 25/11/26.
//

import SwiftUI

struct SecuritySettingsView: View {
    private enum Field: Hashable {
        case currentPassword, newPassword, confirmation
    }

    @FocusState private var focusedField: Field?
    @State private var model = ChangePasswordViewModel()
    @State private var isBiometricEnabled: Bool

    // ponytail: UI-slice default; drive from LAContext.biometryType when wiring LocalAuthentication.
    let biometric: BiometricKind?
    let biometricErrorMessage: String?
    let onBiometricLockChange: ((Bool) -> Void)?
    let changePassword: @MainActor (ChangePasswordRequest) async throws -> Void

    init(
        biometric: BiometricKind? = .faceID,
        isBiometricEnabled: Bool = false,
        biometricErrorMessage: String? = nil,
        onBiometricLockChange: ((Bool) -> Void)? = nil,
        changePassword: @escaping @MainActor (ChangePasswordRequest) async throws -> Void
    ) {
        self.biometric = biometric
        self._isBiometricEnabled = State(initialValue: isBiometricEnabled)
        self.biometricErrorMessage = biometricErrorMessage
        self.onBiometricLockChange = onBiometricLockChange
        self.changePassword = changePassword
    }

    var body: some View {
        @Bindable var model = model

        Form {
            Section {
                Label("Account Security", systemImage: "lock.shield")
                    .font(.title3.bold())
                    .foregroundStyle(Color.themeSurface)
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background {
                        CrimsonHeaderBackdrop().clipShape(.rect(cornerRadius: Theme.cardRadius))
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            if let biometric {
                Section {
                    Toggle(isOn: $isBiometricEnabled) {
                        Label("\(biometric.displayName) Lock", systemImage: biometric.symbolName)
                    }
                    .tint(Color.themePrimary)
                    .onChange(of: isBiometricEnabled) { _, newValue in
                        onBiometricLockChange?(newValue)
                    }

                    if let biometricErrorMessage {
                        Label(biometricErrorMessage, systemImage: "exclamationmark.circle")
                            .font(.footnote)
                            .foregroundStyle(Color.themeCrimsonInk)
                    }
                } header: {
                    Text("App Lock")
                } footer: {
                    Text("Require \(biometric.displayName) or your device passcode when opening Hospitaly.")
                }
            }

            Section {
                SecureField("Current Password", text: $model.currentPassword)
                    .focused($focusedField, equals: .currentPassword)
                    .textContentType(.password)
                SecureField("New Password", text: $model.newPassword)
                    .focused($focusedField, equals: .newPassword)
                    .textContentType(.newPassword)
                SecureField("Confirm New Password", text: $model.confirmation)
                    .focused($focusedField, equals: .confirmation)
                    .textContentType(.newPassword)
            } header: {
                Text("Change Password")
            } footer: {
                Text("Use at least 8 characters for your new password.")
            }

            if let message = securityMessage {
                Section {
                    Text(message)
                        .font(.footnote)
                        .foregroundStyle(Color.themePrimary)
                }
            } else if model.didChange {
                Section {
                    Label("Password updated.", systemImage: "checkmark.circle")
                        .foregroundStyle(Color.themeAvailableText)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .environment(\.colorScheme, .light)
        .hospitalyKeyboardBackground($focusedField)
        .disabled(model.isSaving)
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Security")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(model.isSaving)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryActionButton(title: model.isSaving ? "Updating…" : "Update Password", isLoading: model.isSaving) {
                Task { await model.save(using: changePassword) }
            }
            .disabled(!model.canSave)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .hospitalyActionBar()
        }
    }

    private var securityMessage: String? {
        if let error = model.errorMessage { return error }
        if model.newPassword.utf8.count > 72 { return "Choose a shorter password." }
        if !model.newPassword.isEmpty, model.currentPassword == model.newPassword {
            return "Enter a different new password."
        }
        if !model.confirmation.isEmpty, model.confirmation != model.newPassword {
            return "The new passwords do not match."
        }
        return nil
    }
}

#Preview("Face ID (Default Off)") {
    NavigationStack {
        SecuritySettingsView(biometric: .faceID, changePassword: { _ in })
    }
}

#Preview("Touch ID (Enabled)") {
    NavigationStack {
        SecuritySettingsView(biometric: .touchID, isBiometricEnabled: true, changePassword: { _ in })
    }
}

#Preview("No Biometrics") {
    NavigationStack {
        SecuritySettingsView(biometric: nil, changePassword: { _ in })
    }
}
