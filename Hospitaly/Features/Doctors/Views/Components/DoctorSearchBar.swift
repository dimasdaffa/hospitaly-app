//
//  DoctorSearchBar.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 23/11/26.
//

import SwiftUI

struct DoctorSearchBar: View {
    let searchFocus: FocusState<Bool>.Binding
    @Binding var searchText: String
    @Binding var favoritesOnly: Bool
    @Binding var availableOnly: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color.themeCrimsonInk)

            TextField(
                "Search doctor or specialty...",
                text: $searchText,
                prompt: Text("Search doctor or specialty...")
                    .foregroundStyle(Color.themeMutedText)
            )
            .font(.subheadline)
            .foregroundStyle(Color.themeText)
            .autocorrectionDisabled()
            .submitLabel(.search)
            .focused(searchFocus)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Label("Clear Search", systemImage: "xmark.circle.fill")
                        .labelStyle(.iconOnly)
                        .foregroundStyle(Color.themeSecondaryText)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
            }

            Menu {
                Toggle("Favorites only", isOn: $favoritesOnly)
                Toggle("Available only", isOn: $availableOnly)
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.themePrimary)
                    .frame(width: 44, height: 44)
                    .background {
                        if favoritesOnly || availableOnly {
                            Circle()
                                .fill(Color.themePrimary.opacity(0.10))
                                .frame(width: 32, height: 32)
                        }
                    }
            }
        }
        .padding(.leading, 15)
        .padding(.trailing, 10)
        .frame(minHeight: Theme.heroOverlap * 2)
        .hospitalyGlassSurface(in: Capsule())
        .environment(\.colorScheme, .light)
    }
}

#Preview {
    @Previewable @FocusState var isSearchFocused: Bool
    @Previewable @State var viewModel = DoctorListViewModel(doctors: Doctor.samples)

    DoctorSearchBar(
        searchFocus: $isSearchFocused, searchText: $viewModel.searchText,
        favoritesOnly: $viewModel.favoritesOnly,
        availableOnly: $viewModel.availableOnly
    )
    .padding()
    .hospitalyKeyboardBackground($isSearchFocused)
}
