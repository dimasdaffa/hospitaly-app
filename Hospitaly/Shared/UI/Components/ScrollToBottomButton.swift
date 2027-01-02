//
//  ScrollToBottomButton.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 02/01/27.
//

import SwiftUI

struct ScrollToBottomButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label("Scroll to latest messages", systemImage: "arrow.down")
                .labelStyle(.iconOnly)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.themeCrimsonInk)
                .frame(width: 40, height: 40)
                .hospitalyGlassSurface(in: Circle())
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ScrollToBottomButton(action: {})
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { Theme.roseCanvas.ignoresSafeArea() }
}
