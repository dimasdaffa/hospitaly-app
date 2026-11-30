//
//  AuthLayout.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 29/11/26.
//

import SwiftUI

struct AuthLayout<FormContent: View, Field: Hashable>: View {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let focusedField: FocusState<Field?>.Binding
    @ViewBuilder let form: () -> FormContent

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
                        Text(title)
                            .font(.largeTitle.bold())
                        Text(subtitle)
                            .font(.subheadline)
                    }
                    .foregroundStyle(Color.themeSurface)
                    .padding(.top, 4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .hospitalyPageHero(topInset: geometry.safeAreaInsets.top)

                    form()
                        .padding(Theme.contentInset)
                        .frame(maxWidth: .infinity, alignment: .leading)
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
            .scrollDismissesKeyboard(.interactively)
            .ignoresSafeArea(.container, edges: .top)
        }
        .hospitalyKeyboardBackground(focusedField)
    }
}

extension View {
    func hospitalyAuthField(symbol: String, isFocused: Bool) -> some View {
        HStack(spacing: 11) {
            Image(systemName: symbol)
                .foregroundStyle(Color.themeCrimsonInk)
                .frame(width: 20)
                .accessibilityHidden(true)
            self
                .textFieldStyle(.plain)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 52)
        .background(Color.themeGlassCanvas, in: .rect(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(isFocused ? Color.themeCrimsonInk : Color.themeGlassRose)
                .allowsHitTesting(false)
        }
    }
}

#Preview {
    @Previewable @FocusState var focusedField: Bool?

    AuthLayout(title: "Welcome back", subtitle: "Sign in to your patient account.", focusedField: $focusedField) {
        Text("Sign In")
            .font(.title2.bold())
    }
}
