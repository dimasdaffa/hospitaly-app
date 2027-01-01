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
    @State private var isUpdatingBiometric = false

    let biometric: BiometricKind?
    let confirmedBiometricEnabled: Bool
    let biometricErrorMessage: String?
    let onSetBiometricLock: (@MainActor (Bool) async -> Bool)?
    let supportsPasswordChange: Bool
    let changePassword: @MainActor (ChangePasswordRequest) async throws -> Void

    init(
        biometric: BiometricKind? = nil,
        isBiometricEnabled: Bool = false,
        biometricErrorMessage: String? = nil,
        onSetBiometricLock: (@MainActor (Bool) async -> Bool)? = nil,
        supportsPasswordChange: Bool = true,
        changePassword: @escaping @MainActor (ChangePasswordRequest) async throws -> Void
    ) {
        self.biometric = biometric
        self.confirmedBiometricEnabled = isBiometricEnabled
        self._isBiometricEnabled = State(initialValue: isBiometricEnabled)
        self.biometricErrorMessage = biometricErrorMessage
        self.onSetBiometricLock = onSetBiometricLock
        self.supportsPasswordChange = supportsPasswordChange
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
                    .disabled(isUpdatingBiometric)
                    .onChange(of: confirmedBiometricEnabled) { _, updated in
                        isBiometricEnabled = updated
                    }
                    .onChange(of: isBiometricEnabled) { _, newValue in
                        handleBiometricToggle(newValue)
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

            if supportsPasswordChange {
                Section {
                    PasswordField("Current Password", text: $model.currentPassword)
                        .focused($focusedField, equals: .currentPassword)
                        .textContentType(.password)
                    PasswordField("New Password", text: $model.newPassword)
                        .focused($focusedField, equals: .newPassword)
                        .textContentType(.newPassword)
                    PasswordField("Confirm New Password", text: $model.confirmation)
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
            } else {
                Section {
                    Label("Signed in with Apple", systemImage: "apple.logo")
                        .foregroundStyle(Color.themeText)
                } header: {
                    Text("Sign-In Method")
                } footer: {
                    Text("Your sign-in credentials are managed by your Apple Account. You can still use App Lock above.")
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
            if supportsPasswordChange {
                PrimaryActionButton(title: model.isSaving ? "Updating…" : "Update Password", isLoading: model.isSaving) {
                    Task { await model.save(using: changePassword) }
                }
                .disabled(!model.canSave)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .hospitalyActionBar()
            }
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

    private func handleBiometricToggle(_ newValue: Bool) {
        guard let onSetBiometricLock, !isUpdatingBiometric, newValue != confirmedBiometricEnabled else { return }
        isUpdatingBiometric = true
        Task {
            let finalValue = await onSetBiometricLock(newValue)
            isBiometricEnabled = finalValue
            isUpdatingBiometric = false
        }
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

#Preview("Apple Account (Face ID)") {
    NavigationStack {
        SecuritySettingsView(
            biometric: .faceID,
            isBiometricEnabled: true,
            supportsPasswordChange: false,
            changePassword: { _ in }
        )
    }
}
