//
//  AssistantPromptStripView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import SwiftUI

struct AssistantPromptStripView: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: "sparkles")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.themeSurface)
                    .frame(width: 40, height: 40)
                    .background(Theme.crimsonGradient, in: .rect(cornerRadius: 13))

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text("Care Assistant")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.themeText)

                        Text("AI")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(Color.themeCrimsonInk)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.themeGlassRose, in: Capsule())
                    }

                    Text("Not sure which specialist? Ask for triage or clinic FAQ")
                        .font(.caption)
                        .foregroundStyle(Color.themeSecondaryText)
                        .lineLimit(2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.themeSecondaryText)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(minHeight: 56)
            .hospitalyGlassSurface(in: RoundedRectangle(cornerRadius: 20))
            .contentShape(.rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open Care Assistant. Not sure which specialist? Ask for triage or clinic FAQ.")
    }
}

#Preview("Home Prompt Strip") {
    AssistantPromptStripView(action: {})
        .padding()
        .background { Theme.roseCanvas.ignoresSafeArea() }
}
