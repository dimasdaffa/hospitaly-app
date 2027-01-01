//
//  RegisterView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 25/11/26.
//

import SwiftUI

struct RegisterView: View {
    private enum Field: Hashable {
        case name, email, password, confirmation
    }

    @FocusState private var focusedField: Field?
    @State private var model = RegisterViewModel()

    let onRegister: @MainActor (RegisterRequest) async throws -> String
    let onReturnToSignIn: () -> Void
    let onRegistered: (LoginRequest) -> Void

    var body: some View {
        AuthLayout(
            title: "Create your account", subtitle: "Register for access to Hospitaly’s patient services.",
            focusedField: $focusedField
        ) {
            VStack(alignment: .leading, spacing: 18) {
                Text("Sign Up")
                    .font(.title2.bold())
                fields.disabled(model.isSubmitting)
                submitButton

                HStack(spacing: 6) {
                    Text("Already have an account?")
                        .foregroundStyle(Color.themeSecondaryText)
                    Button("Sign In", action: onReturnToSignIn)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.themeCrimsonInk)
                        .frame(minHeight: 44)
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity)
                .disabled(model.isSubmitting)
            }
        }
    }

    private var fields: some View {
        @Bindable var model = model

        return VStack(alignment: .leading, spacing: 16) {
            field("Full Name", symbol: "person", focus: .name) {
                TextField("Full Name", text: $model.name, prompt: Text(""))
                    .textContentType(.name)
                    .submitLabel(.next)
                    .onSubmit { focusedField = .email }
            }

            field("Email", symbol: "envelope", focus: .email) {
                TextField("Email", text: $model.email, prompt: Text("name@example.com"))
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.next)
                    .onSubmit { focusedField = .password }
            }

            VStack(alignment: .leading, spacing: 6) {
                field("Password", symbol: "lock", focus: .password) {
                    PasswordField("Password", text: $model.password, prompt: Text(""))
                        .textContentType(.newPassword)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .confirmation }
                }

                Text("Use at least 8 characters.")
                    .font(.footnote)
                    .foregroundStyle(Color.themeSecondaryText)
            }

            field("Confirm Password", symbol: "lock", focus: .confirmation) {
                PasswordField("Confirm Password", text: $model.confirmation, prompt: Text(""))
                    .textContentType(.newPassword)
                    .submitLabel(.go)
                    .onSubmit(register)
            }

            if let message = registrationMessage {
                Label(message, systemImage: "exclamationmark.circle.fill")
                    .font(.footnote)
                    .foregroundStyle(Color.themeCrimsonInk)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.themeGlassRose, in: .rect(cornerRadius: 12))
            }
        }
    }

    private func field<Control: View>(
        _ title: LocalizedStringKey, symbol: String, focus: Field, @ViewBuilder control: () -> Control
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.themeText)

            control()
                .focused($focusedField, equals: focus)
                .hospitalyAuthField(symbol: symbol, isFocused: focusedField == focus)
        }
    }

    private var submitButton: some View {
        PrimaryActionButton(
            title: model.isSubmitting ? "Creating Account…" : "Create Account",
            icon: "arrow.right", cornerRadius: 27, isLoading: model.isSubmitting, action: register
        )
        .disabled(!model.canRegister)
    }

    private var registrationMessage: String? {
        if let error = model.errorMessage { return error }
        if model.password.utf8.count > 72 { return "Choose a shorter password." }
        if !model.confirmation.isEmpty, model.confirmation != model.password {
            return "The passwords do not match."
        }
        return nil
    }

    private func register() {
        guard model.canRegister else { return }
        focusedField = nil

        Task {
            if let credentials = await model.register(using: onRegister) {
                onRegistered(credentials)
            }
        }
    }
}

#Preview {
    RegisterView(onRegister: { $0.email }, onReturnToSignIn: {}, onRegistered: { _ in })
}

#Preview("Email Already Registered") {
    RegisterView(
        onRegister: { _ in throw APIError.httpStatus(409) }, onReturnToSignIn: {}, onRegistered: { _ in }
    )
}
