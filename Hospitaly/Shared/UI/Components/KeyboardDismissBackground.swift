//
//  KeyboardDismissBackground.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 30/11/26.
//

import SwiftUI

extension View {
    func hospitalyKeyboardBackground(_ focus: FocusState<Bool>.Binding) -> some View {
        keyboardBackground(isFocused: focus.wrappedValue) { focus.wrappedValue = false }
    }

    func hospitalyKeyboardBackground<Field: Hashable>(_ focus: FocusState<Field?>.Binding) -> some View {
        keyboardBackground(isFocused: focus.wrappedValue != nil) { focus.wrappedValue = nil }
    }

    private func keyboardBackground(isFocused: Bool, dismiss: @escaping () -> Void) -> some View {
        contentShape(.interaction, Rectangle())
            .gesture(TapGesture().onEnded { _ in dismiss() }, isEnabled: isFocused)
            .background {
                Theme.roseCanvas.ignoresSafeArea()
            }
    }
}

#Preview("Dismiss Keyboard") {
    @Previewable @State var draft = ""
    @Previewable @FocusState var isEditing: Bool

    ScrollView {
        VStack(spacing: 16) {
            TextField("Write a message…", text: $draft)
                .textFieldStyle(.roundedBorder)
                .focused($isEditing)
            Button("Clear Draft") { draft = "" }
        }
        .padding()
    }
    .hospitalyKeyboardBackground($isEditing)
}
