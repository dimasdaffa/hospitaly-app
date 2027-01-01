//
//  BiometricLockView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import SwiftUI

struct BiometricLockView: View {
    let biometric: BiometricKind
    var isUnlocking = false
    var errorMessage: String? = nil
    let onUnlock: () -> Void
    let onSignInWithPassword: () -> Void

    private var unlockButtonTitle: LocalizedStringKey {
        isUnlocking ? "Unlocking…" : "Unlock with \(biometric.displayName)"
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: -Theme.heroOverlap) {
                    VStack(alignment: .leading, spacing: 9) {
                        Image("HospitalyLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 56, height: 56)
                            .clipShape(.rect(cornerRadius: 14))
                            .frame(maxWidth: .infinity)
                            .padding(.bottom, 4)
                            .accessibilityLabel("Hospitaly")
                        Text("Welcome back")
                            .font(.largeTitle.bold())
                        Text("Unlock to access your appointments and health records.")
                            .font(.subheadline)
                    }
                    .foregroundStyle(Color.themeSurface)
                    .padding(.top, 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .hospitalyPageHero(topInset: geometry.safeAreaInsets.top)

                    VStack(spacing: 18) {
                        Image(systemName: biometric.symbolName)
                            .font(.system(size: 34, weight: .medium))
                            .foregroundStyle(Color.themeCrimsonInk)
                            .frame(width: 72, height: 72)
                            .background(Color.themeGlassRose, in: .rect(cornerRadius: 20))
                            .accessibilityHidden(true)

                        VStack(spacing: 8) {
                            Text("Session Locked")
                                .font(.title2.bold())
                                .foregroundStyle(Color.themeText)

                            Text("Use \(biometric.displayName) or your device passcode to continue.")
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

                        PrimaryActionButton(
                            title: unlockButtonTitle,
                            icon: biometric.symbolName,
                            cornerRadius: 27,
                            isLoading: isUnlocking,
                            action: unlock
                        )

                        Button("Sign In with Password", action: signInWithPassword)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.themeCrimsonInk)
                            .frame(minHeight: 44)
                            .disabled(isUnlocking)
                    }
                    .padding(Theme.contentInset)
                    .frame(maxWidth: .infinity)
                    .hospitalyGlassSurface(in: RoundedRectangle(cornerRadius: Theme.heroRadius))
                    .padding(.horizontal, Theme.contentInset)
                    .frame(maxWidth: Theme.dashboardWidth)
                    .padding(.bottom, 28)
                    .environment(\.colorScheme, .light)
                    .foregroundStyle(Color.themeText)
                    .tint(Color.themePrimary)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(.container, edges: .top)
        }
        .background { Theme.roseCanvas.ignoresSafeArea() }
    }

    private func unlock() {
        onUnlock()
    }

    private func signInWithPassword() {
        onSignInWithPassword()
    }
}

#Preview("Face ID") {
    BiometricLockView(biometric: .faceID, onUnlock: {}, onSignInWithPassword: {})
}

#Preview("Touch ID") {
    BiometricLockView(biometric: .touchID, onUnlock: {}, onSignInWithPassword: {})
}

#Preview("Unlock Failed") {
    BiometricLockView(
        biometric: .faceID,
        errorMessage: "Face ID couldn’t verify your identity. Try again or sign in with your password.",
        onUnlock: {},
        onSignInWithPassword: {}
    )
}

#Preview("Unlocking") {
    BiometricLockView(biometric: .faceID, isUnlocking: true, onUnlock: {}, onSignInWithPassword: {})
}
