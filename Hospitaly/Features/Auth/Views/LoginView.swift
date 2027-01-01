//
//  LoginView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import AuthenticationServices
import SwiftUI

struct LoginView: View {
    private enum Field: Hashable {
        case email, password
    }

    @FocusState private var focusedField: Field?
    @State private var viewModel = LoginViewModel()
    @State private var showsRegistration = false
    @State private var didRegister = false

    let onSignIn: @MainActor (LoginRequest) async throws -> Void
    let onCheckConnection: @MainActor () async throws -> Void
    var onRegister: (@MainActor (RegisterRequest) async throws -> String)?
    // ponytail: UI-slice hooks; wire to AuthService + SessionStore when adding POST /api/auth/apple.
    var isAppleSigningIn = false
    var onAppleRequest: ((ASAuthorizationAppleIDRequest) -> Void)? = nil
    var onAppleCompletion: ((Result<ASAuthorization, Error>) -> Void)? = nil

    var body: some View {
        if showsRegistration, let onRegister {
            RegisterView(
                onRegister: onRegister,
                onReturnToSignIn: { showsRegistration = false }
            ) { credentials in
                viewModel.useRegisteredCredentials(credentials)
                didRegister = true
                showsRegistration = false
            }
        } else {
            AuthLayout(
                title: "Welcome back", subtitle: "Sign in to manage your appointments and health records.",
                focusedField: $focusedField
            ) {
                form
            }
        }
    }

    private var form: some View {
        @Bindable var model = viewModel

        return VStack(alignment: .leading, spacing: 18) {
            Text("Sign In")
                .font(.title2.bold())

            VStack(spacing: 12) {
                TextField("Email", text: $model.email)
                    .textContentType(.username)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.next)
                    .focused($focusedField, equals: .email)
                    .onSubmit { focusedField = .password }
                    .hospitalyAuthField(symbol: "envelope", isFocused: focusedField == .email)

                PasswordField("Password", text: $model.password)
                    .textContentType(.password)
                    .submitLabel(.go)
                    .onSubmit(signIn)
                    .focused($focusedField, equals: .password)
                    .hospitalyAuthField(symbol: "lock", isFocused: focusedField == .password)
            }
            .disabled(model.isSigningIn)

            if let message = model.errorMessage {
                Label(message, systemImage: "exclamationmark.circle")
                    .font(.footnote)
                    .foregroundStyle(Color.themeCrimsonInk)
            } else if didRegister {
                Label("Account created. Tap Sign In to continue.", systemImage: "checkmark.circle")
                    .font(.footnote)
                    .foregroundStyle(Color.themeAvailableText)
            }

            PrimaryActionButton(
                title: model.isSigningIn ? "Signing In…" : "Sign In",
                icon: "arrow.right", cornerRadius: 27, isLoading: model.isSigningIn, action: signIn
            )
            .disabled(!model.canSignIn)

            AppleSignInSection(
                isDisabled: model.isSigningIn,
                isLoading: isAppleSigningIn,
                onRequest: { request in
                    focusedField = nil
                    onAppleRequest?(request)
                },
                onCompletion: { result in
                    onAppleCompletion?(result)
                }
            )

            if onRegister != nil {
                HStack(spacing: 6) {
                    Text("New to Hospitaly?")
                        .foregroundStyle(Color.themeSecondaryText)
                    Button("Sign Up") {
                        focusedField = nil
                        showsRegistration = true
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.themeCrimsonInk)
                    .frame(minHeight: 44)
                }
                .font(.subheadline)
                .frame(maxWidth: .infinity)
                .disabled(model.isSigningIn)
            }

            #if DEBUG
            connectionCheck
            #endif
        }
    }

    #if DEBUG
    private var connectionCheck: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button(viewModel.isCheckingConnection ? "Checking Connection…" : "Check API Connection") {
                Task { await viewModel.checkConnection(using: onCheckConnection) }
            }
            .disabled(viewModel.isCheckingConnection)
            .foregroundStyle(Color.themePrimary)

            if let message = viewModel.connectionMessage {
                Text(message)
                    .foregroundStyle(Color.themeSecondaryText)
            }
        }
        .font(.footnote)
    }
    #endif

    private func signIn() {
        guard viewModel.canSignIn else { return }
        focusedField = nil
        didRegister = false
        Task { await viewModel.signIn(using: onSignIn) }
    }
}

#Preview {
    LoginView(onSignIn: { _ in }, onCheckConnection: {}, onRegister: { $0.email })
}

#Preview("Apple Sign In Loading") {
    LoginView(
        onSignIn: { _ in },
        onCheckConnection: {},
        onRegister: { $0.email },
        isAppleSigningIn: true
    )
}
