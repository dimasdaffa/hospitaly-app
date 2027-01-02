//
//  AppleSignInSection.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import AuthenticationServices
import SwiftUI

struct AppleSignInSection: View {
    var isDisabled = false
    var isLoading = false
    var onRequest: (ASAuthorizationAppleIDRequest) -> Void = { _ in }
    var onCompletion: (Result<ASAuthorization, Error>) -> Void = { _ in }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Rectangle()
                    .fill(Color.themeDivider)
                    .frame(height: 1)

                Text("or")
                    .font(.footnote)
                    .foregroundStyle(Color.themeSecondaryText)

                Rectangle()
                    .fill(Color.themeDivider)
                    .frame(height: 1)
            }

            SignInWithAppleButton(.signIn, onRequest: onRequest, onCompletion: onCompletion)
                .signInWithAppleButtonStyle(.black)
                .frame(height: 50)
                .disabled(isDisabled || isLoading)

            if isLoading {
                LoadingStateView("Signing in with Apple…")
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

#Preview("Default") {
    AppleSignInSection()
        .padding(Theme.contentInset)
        .hospitalyGlassSurface(in: RoundedRectangle(cornerRadius: Theme.heroRadius))
        .padding(Theme.contentInset)
        .background { Theme.roseCanvas.ignoresSafeArea() }
}

#Preview("Loading") {
    AppleSignInSection(isLoading: true)
        .padding(Theme.contentInset)
        .hospitalyGlassSurface(in: RoundedRectangle(cornerRadius: Theme.heroRadius))
        .padding(Theme.contentInset)
        .background { Theme.roseCanvas.ignoresSafeArea() }
}
