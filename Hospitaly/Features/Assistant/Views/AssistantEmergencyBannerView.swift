//
//  AssistantEmergencyBannerView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import SwiftUI

struct AssistantEmergencyBannerView: View {
    private let emergencyPhoneURL = URL(string: "tel://119")

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.headline)
                    .foregroundStyle(Color.themeSurface)

                Text("Potential Medical Emergency")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color.themeSurface)
            }

            Text("Please go to the nearest ER (IGD) or call emergency services immediately. Do not wait for a routine appointment.")
                .font(.caption)
                .foregroundStyle(Color.themeSurface.opacity(0.95))

            if let emergencyPhoneURL {
                Link(destination: emergencyPhoneURL) {
                    Label("Call Emergency 119", systemImage: "phone.fill")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(Color.themePrimary)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(Color.themeSurface, in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .padding(14)
        .background(Color.themePrimary, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .contain)
    }
}

#Preview("Emergency Banner") {
    AssistantEmergencyBannerView()
        .padding()
        .background(Color.themeCanvas.ignoresSafeArea())
}
