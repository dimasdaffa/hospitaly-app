//
//  SessionStore.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import AuthenticationServices
import Foundation
import Observation

@Observable
final class SessionStore {
    enum Phase: Equatable {
        case restoring
        case locked(BiometricKind, errorMessage: String?)
        case signedOut
        case signedIn(UserProfile)
        case restoreFailed(String)
    }

    private(set) var phase: Phase
    private(set) var isBiometricLockEnabled: Bool
    private(set) var isUnlockingBiometric = false
    private(set) var biometricSettingsError: String?
    private(set) var pendingBiometricOptIn: BiometricKind?
    private(set) var isEnablingBiometricOptIn = false
    private(set) var biometricOptInError: String?

    @ObservationIgnored private var activeToken: String?
    @ObservationIgnored private var profileRefreshTask: Task<Void, Never>?
    @ObservationIgnored private var isRestoring = false
    @ObservationIgnored private var isSigningIn = false
    @ObservationIgnored private var isRegistering = false

    private let authService: AuthService
    private let profileService: ProfileService
    private let tokenStore: TokenStore
    private let biometricAuthenticator: BiometricAuthenticator
    private let appleCoordinator: AppleSignInCoordinator
    private let defaults: UserDefaults

    var availableBiometric: BiometricKind? {
        biometricAuthenticator.availableBiometric()
    }

    var supportsPasswordChange: Bool {
        guard case .signedIn(let profile) = phase else { return true }
        return profile.supportsPasswordChange ?? true
    }

    private var biometricLockKey: String {
        "hospitaly.biometricLock.\(tokenStore.account)"
    }

    init(
        authService: AuthService,
        profileService: ProfileService,
        tokenStore: TokenStore,
        biometricAuthenticator: BiometricAuthenticator = .live,
        appleCoordinator: AppleSignInCoordinator = .live,
        defaults: UserDefaults = .standard,
        phase: Phase = .restoring
    ) {
        self.authService = authService
        self.profileService = profileService
        self.tokenStore = tokenStore
        self.biometricAuthenticator = biometricAuthenticator
        self.appleCoordinator = appleCoordinator
        self.defaults = defaults
        self.phase = phase
        self.isBiometricLockEnabled = defaults.bool(forKey: "hospitaly.biometricLock.\(tokenStore.account)")
    }

    func restore() async {
        switch phase {
        case .signedIn, .signedOut, .locked:
            return
        case .restoring, .restoreFailed:
            break
        }

        guard !isRestoring else { return }
        isRestoring = true
        phase = .restoring
        defer { isRestoring = false }

        do {
            guard let token = try tokenStore.read() else {
                setBiometricLockPreference(false)
                phase = .signedOut
                return
            }

            // ponytail: JWT stays encrypted at rest in Keychain (WhenUnlockedThisDeviceOnly) and is gated by LAContext on cold launch/restore. Upgrade to SecAccessControl(.userPresence) if per-item hardware ACL is ever required.
            if isBiometricLockEnabled {
                if let biometric = availableBiometric {
                    phase = .locked(biometric, errorMessage: nil)
                    await performBiometricUnlock(biometric: biometric)
                } else {
                    discardSavedSession()
                }
                return
            }

            // ponytail: cached UserProfile lives in Keychain (WhenUnlockedThisDeviceOnly) and is cleared on signOut() for instant dashboard restore.
            if let cachedProfile = tokenStore.readProfile(), cachedProfile.role == "patient" {
                enterSignedInOptimistically(token: token, cachedProfile: cachedProfile)
                return
            }

            if await isAppleCredentialRevoked() {
                discardSavedSession()
                return
            }

            let profile = try await patientProfile(token: token)
            try Task.checkCancellation()
            try? tokenStore.saveProfile(profile)
            activeToken = token
            phase = .signedIn(profile)
        } catch APIError.httpStatus(401) {
            discardSavedSession()
        } catch SessionError.patientAccountRequired {
            discardSavedSession()
        } catch TokenStoreError.invalidToken {
            discardSavedSession()
        } catch is CancellationError {
            phase = .restoreFailed("Session restoration was interrupted. Try again.")
        } catch {
            phase = .restoreFailed(error.patientMessage("Your session couldn’t be restored. Try again or sign in again."))
        }
    }

    func unlockWithBiometrics() async {
        guard case .locked(let biometric, _) = phase, !isUnlockingBiometric else { return }
        await performBiometricUnlock(biometric: biometric)
    }

    func signIn(_ request: LoginRequest) async throws {
        guard phase == .signedOut, !isSigningIn, !isRegistering else { throw SessionError.signInUnavailable }
        isSigningIn = true
        defer { isSigningIn = false }

        let token: String
        do {
            token = try await authService.signIn(request)
        } catch APIError.httpStatus(401) {
            throw SessionError.invalidCredentials
        }

        let profile = try await patientProfile(token: token)
        try Task.checkCancellation()
        try completeSignIn(token: token, profile: profile)
    }

    func signInWithApple(credential: ASAuthorizationAppleIDCredential, rawNonce: String) async throws {
        guard phase == .signedOut, !isSigningIn, !isRegistering else { throw SessionError.signInUnavailable }
        isSigningIn = true
        defer { isSigningIn = false }

        guard let tokenData = credential.identityToken,
              let identityToken = String(data: tokenData, encoding: .utf8),
              !identityToken.isEmpty else {
            throw APIError.invalidPayload
        }

        let formattedName = credential.fullName.map {
            PersonNameComponentsFormatter().string(from: $0).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        let fullName = formattedName?.isEmpty == false ? formattedName : nil

        let token = try await authService.signInWithApple(
            AppleSignInRequest(
                identityToken: identityToken,
                nonce: rawNonce,
                fullName: fullName,
                email: credential.email
            )
        )
        let profile = try await patientProfile(token: token)
        try Task.checkCancellation()
        try? tokenStore.saveAppleUserID(credential.user)
        try completeSignIn(token: token, profile: profile)
    }

    func handleAppleCredentialRevoked() {
        guard tokenStore.readAppleUserID() != nil else { return }
        switch phase {
        case .signedIn, .locked:
            discardSavedSession()
        case .restoring, .signedOut, .restoreFailed:
            break
        }
    }

    func signOut() throws {
        profileRefreshTask?.cancel()
        profileRefreshTask = nil
        try tokenStore.remove()
        activeToken = nil
        setBiometricLockPreference(false)
        pendingBiometricOptIn = nil
        biometricOptInError = nil
        biometricSettingsError = nil
        phase = .signedOut
    }

    func setBiometricLock(_ enabled: Bool) async -> Bool {
        biometricSettingsError = nil
        guard enabled else {
            setBiometricLockPreference(false)
            return false
        }

        guard let biometric = availableBiometric else {
            biometricSettingsError = BiometricAuthError.unavailable.localizedDescription
            return false
        }

        do {
            try await biometricAuthenticator.authenticate(
                "Confirm \(biometric.displayName) to lock Hospitaly when opening the app."
            )
            setBiometricLockPreference(true)
            if case .signedIn(let profile) = phase {
                defaults.set(true, forKey: biometricPromptKey(for: profile.id))
            }
            return true
        } catch BiometricAuthError.cancelled, is CancellationError {
            return false
        } catch {
            biometricSettingsError = error.patientMessage("Couldn’t enable \(biometric.displayName). Try again.")
            return false
        }
    }

    func enableBiometricFromOptIn() async {
        guard let biometric = pendingBiometricOptIn, !isEnablingBiometricOptIn else { return }
        isEnablingBiometricOptIn = true
        biometricOptInError = nil
        defer { isEnablingBiometricOptIn = false }

        do {
            try await biometricAuthenticator.authenticate(
                "Confirm \(biometric.displayName) to lock Hospitaly when opening the app."
            )
            setBiometricLockPreference(true)
            if case .signedIn(let profile) = phase {
                defaults.set(true, forKey: biometricPromptKey(for: profile.id))
            }
            pendingBiometricOptIn = nil
        } catch BiometricAuthError.cancelled, is CancellationError {
            return
        } catch {
            biometricOptInError = error.patientMessage(
                "Couldn’t enable \(biometric.displayName) right now. You can turn it on later in Profile → Security."
            )
        }
    }

    func dismissBiometricOptIn() {
        if case .signedIn(let profile) = phase {
            defaults.set(true, forKey: biometricPromptKey(for: profile.id))
        }
        pendingBiometricOptIn = nil
        biometricOptInError = nil
    }

    func discardSavedSession() {
        do {
            try signOut()
        } catch {
            phase = .restoreFailed(error.patientMessage("Your saved session couldn’t be removed. Try signing out again."))
        }
    }

    func checkConnection() async throws {
        try await authService.checkConnection()
    }

    func register(_ request: RegisterRequest) async throws -> String {
        guard phase == .signedOut, !isSigningIn, !isRegistering else { throw SessionError.signInUnavailable }
        isRegistering = true
        defer { isRegistering = false }
        return try await authService.register(request)
    }

    func updateProfile(_ request: ProfileUpdateRequest) async throws {
        guard case .signedIn(let current) = phase else { throw APIError.httpStatus(401) }
        try await withPatientToken { token in
            let updated = try await profileService.update(request, token: token)
            guard updated.id == current.id, updated.role == "patient" else { throw APIError.invalidPayload }
            try Task.checkCancellation()
            guard case .signedIn(let active) = phase, active.id == current.id,
                  activeToken == token else { throw CancellationError() }
            try? tokenStore.saveProfile(updated)
            phase = .signedIn(updated)
        }
    }

    func uploadProfilePhoto(_ jpeg: Data) async throws -> String {
        try await withPatientToken { try await profileService.uploadPhoto(jpeg, token: $0) }
    }

    func profileAvatarURL(_ profile: UserProfile) -> URL? {
        profileService.avatarURL(profile)
    }

    func changePassword(_ request: ChangePasswordRequest) async throws {
        try await withPatientToken { token in
            do {
                try await authService.changePassword(request, token: token)
            } catch APIError.httpStatus(401) {
                // Vapor also returns 401 when the current password is wrong.
                _ = try await patientProfile(token: token)
                throw SessionError.incorrectCurrentPassword
            }
        }
    }

    func withPatientToken<Response>(_ request: @MainActor (String) async throws -> Response) async throws -> Response {
        guard case .signedIn = phase else { throw APIError.httpStatus(401) }
        let token: String
        if let cached = activeToken {
            token = cached
        } else if let stored = try tokenStore.read() {
            activeToken = stored
            token = stored
        } else {
            discardSavedSession()
            throw APIError.httpStatus(401)
        }

        do {
            return try await request(token)
        } catch APIError.httpStatus(401) {
            if !Task.isCancelled, activeToken == token {
                discardSavedSession()
            }
            throw APIError.httpStatus(401)
        }
    }

    private func performBiometricUnlock(biometric: BiometricKind) async {
        guard !isUnlockingBiometric else { return }
        isUnlockingBiometric = true
        defer { isUnlockingBiometric = false }

        phase = .locked(biometric, errorMessage: nil)

        do {
            try await biometricAuthenticator.authenticate(
                "Unlock Hospitaly to access your appointments and health records."
            )
        } catch BiometricAuthError.cancelled, is CancellationError {
            phase = .locked(biometric, errorMessage: nil)
            return
        } catch BiometricAuthError.unavailable {
            discardSavedSession()
            return
        } catch {
            phase = .locked(
                biometric,
                errorMessage: error.patientMessage("We couldn’t verify your identity. Try again or sign in with your password.")
            )
            return
        }

        do {
            guard let token = try tokenStore.read() else {
                discardSavedSession()
                return
            }

            if let cachedProfile = tokenStore.readProfile(), cachedProfile.role == "patient" {
                enterSignedInOptimistically(token: token, cachedProfile: cachedProfile)
                return
            }

            if await isAppleCredentialRevoked() {
                discardSavedSession()
                return
            }

            let profile = try await patientProfile(token: token)
            try Task.checkCancellation()
            guard case .locked = phase else { return }
            try? tokenStore.saveProfile(profile)
            activeToken = token
            phase = .signedIn(profile)
        } catch APIError.httpStatus(401) {
            discardSavedSession()
        } catch SessionError.patientAccountRequired {
            discardSavedSession()
        } catch TokenStoreError.invalidToken {
            discardSavedSession()
        } catch is CancellationError {
            phase = .locked(biometric, errorMessage: nil)
        } catch {
            phase = .restoreFailed(error.patientMessage("Your session couldn’t be restored. Try again or sign in again."))
        }
    }

    private func setBiometricLockPreference(_ enabled: Bool) {
        isBiometricLockEnabled = enabled
        defaults.set(enabled, forKey: biometricLockKey)
    }

    private func biometricPromptKey(for userID: UUID) -> String {
        "hospitaly.biometricOptInPrompted.\(tokenStore.account).\(userID.uuidString)"
    }

    private func enterSignedInOptimistically(token: String, cachedProfile: UserProfile) {
        activeToken = token
        phase = .signedIn(cachedProfile)
        profileRefreshTask?.cancel()
        profileRefreshTask = Task { [weak self] in
            await self?.revalidateSession(token: token, expectedUserID: cachedProfile.id)
        }
    }

    private func revalidateSession(token: String, expectedUserID: UUID) async {
        if await isAppleCredentialRevoked() {
            if !Task.isCancelled, activeToken == token {
                discardSavedSession()
            }
            return
        }

        do {
            let fresh = try await patientProfile(token: token)
            guard !Task.isCancelled, activeToken == token else { return }
            guard fresh.id == expectedUserID else {
                discardSavedSession()
                return
            }
            try? tokenStore.saveProfile(fresh)
            phase = .signedIn(fresh)
        } catch APIError.httpStatus(401) {
            if !Task.isCancelled, activeToken == token {
                discardSavedSession()
            }
        } catch SessionError.patientAccountRequired {
            if !Task.isCancelled, activeToken == token {
                discardSavedSession()
            }
        } catch {
            return
        }
    }

    private func completeSignIn(token: String, profile: UserProfile) throws {
        try tokenStore.save(token)
        try? tokenStore.saveProfile(profile)
        activeToken = token
        biometricSettingsError = nil
        phase = .signedIn(profile)

        if let biometric = availableBiometric,
           !isBiometricLockEnabled,
           !defaults.bool(forKey: biometricPromptKey(for: profile.id)) {
            biometricOptInError = nil
            pendingBiometricOptIn = biometric
        }
    }

    private func isAppleCredentialRevoked() async -> Bool {
        guard let appleUserID = tokenStore.readAppleUserID() else { return false }
        return await appleCoordinator.credentialState(appleUserID) == .revoked
    }

    private func patientProfile(token: String) async throws -> UserProfile {
        let profile = try await profileService.currentUser(token: token)
        guard profile.role == "patient" else { throw SessionError.patientAccountRequired }
        return profile
    }
}
