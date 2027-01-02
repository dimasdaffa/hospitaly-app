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
    @State private var isAppleSigningIn = false
    @State private var currentAppleNonce: String?
    @State private var appleErrorMessage: String?

    let onSignIn: @MainActor (LoginRequest) async throws -> Void
    let onCheckConnection: @MainActor () async throws -> Void
    var onRegister: (@MainActor (RegisterRequest) async throws -> String)?
    var onSignInWithApple: (@MainActor (ASAuthorizationAppleIDCredential, String) async throws -> Void)? = nil
    var previewAppleLoading = false

    private var showsAppleLoading: Bool {
        isAppleSigningIn || previewAppleLoading
    }

    private var isBusy: Bool {
        viewModel.isSigningIn || showsAppleLoading
    }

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
            .disabled(isBusy)

            if let message = appleErrorMessage ?? model.errorMessage {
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
            .disabled(!model.canSignIn || showsAppleLoading)

            AppleSignInSection(
                isDisabled: model.isSigningIn,
                isLoading: showsAppleLoading,
                onRequest: prepareAppleRequest,
                onCompletion: handleAppleAuthorization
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
                .disabled(isBusy)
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
        guard viewModel.canSignIn, !showsAppleLoading else { return }
        focusedField = nil
        didRegister = false
        appleErrorMessage = nil
        Task { await viewModel.signIn(using: onSignIn) }
    }

    private func prepareAppleRequest(_ request: ASAuthorizationAppleIDRequest) {
        focusedField = nil
        didRegister = false
        appleErrorMessage = nil
        let nonce = AppleSignInCoordinator.randomNonce()
        currentAppleNonce = nonce
        request.requestedScopes = [.fullName, .email]
        request.nonce = AppleSignInCoordinator.sha256Hex(nonce)
    }

    private func handleAppleAuthorization(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .success(let authorization):
            guard let onSignInWithApple,
                  let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
                  let rawNonce = currentAppleNonce else {
                currentAppleNonce = nil
                appleErrorMessage = "Couldn’t sign in with Apple. Try again."
                return
            }
            currentAppleNonce = nil
            isAppleSigningIn = true
            Task {
                defer { isAppleSigningIn = false }
                do {
                    try await onSignInWithApple(credential, rawNonce)
                } catch is CancellationError {
                    return
                } catch {
                    appleErrorMessage = error.patientMessage("Couldn’t sign in with Apple. Try again.")
                }
            }
        case .failure(let error):
            currentAppleNonce = nil
            if (error as? ASAuthorizationError)?.code == .canceled {
                return
            }
            appleErrorMessage = "Couldn’t sign in with Apple. Try again."
        }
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
        previewAppleLoading: true
    )
}
