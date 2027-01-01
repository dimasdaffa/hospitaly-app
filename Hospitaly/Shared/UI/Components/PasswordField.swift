//
//  PasswordField.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import SwiftUI

struct PasswordField: View {
    private let title: LocalizedStringKey
    @Binding private var text: String
    private let prompt: Text?

    @State private var isRevealed = false

    init(_ title: LocalizedStringKey, text: Binding<String>, prompt: Text? = nil) {
        self.title = title
        self._text = text
        self.prompt = prompt
    }

    var body: some View {
        HStack(spacing: 8) {
            if isRevealed {
                TextField(title, text: $text, prompt: prompt)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } else {
                SecureField(title, text: $text, prompt: prompt)
            }

            Button(
                isRevealed ? "Hide password" : "Show password",
                systemImage: isRevealed ? "eye.slash" : "eye",
                action: toggleVisibility
            )
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .foregroundStyle(Color.themeSecondaryText)
            .frame(minWidth: 32, minHeight: 32)
            .contentShape(.rect)
        }
    }

    private func toggleVisibility() {
        isRevealed.toggle()
    }
}

#Preview {
    @Previewable @State var authPassword = "secretpassword"
    @Previewable @State var formPassword = "newpassword123"

    VStack(spacing: 20) {
        PasswordField("Password", text: $authPassword)
            .textContentType(.password)
            .hospitalyAuthField(symbol: "lock", isFocused: false)
            .padding(.horizontal)

        Form {
            PasswordField("New Password", text: $formPassword)
                .textContentType(.newPassword)
        }
    }
    .background { Theme.roseCanvas.ignoresSafeArea() }
}
