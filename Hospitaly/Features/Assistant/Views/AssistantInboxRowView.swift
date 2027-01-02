//
//  AssistantInboxRowView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import SwiftUI

struct AssistantInboxRowView: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 13) {
                Image(systemName: "sparkles")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(Color.themeSurface)
                    .frame(width: 44, height: 44)
                    .background(Theme.crimsonGradient, in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("Hospitaly Care Assistant")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.themeText)
                            .lineLimit(1)

                        Text("AI")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(Color.themeCrimsonInk)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.themeGlassRose, in: Capsule())
                    }

                    Text("Triage symptoms, find specialists & clinic FAQ")
                        .font(.footnote)
                        .foregroundStyle(Color.themeSecondaryText)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.themeMutedText)
            }
            .padding(14)
            .hospitalyPanel(cornerRadius: 20)
            .contentShape(.rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Hospitaly Care Assistant. Triage symptoms, find specialists and clinic FAQ.")
    }
}

#Preview("Pinned Inbox Row") {
    AssistantInboxRowView(action: {})
        .padding()
        .background(Color.themeCanvas.ignoresSafeArea())
}
