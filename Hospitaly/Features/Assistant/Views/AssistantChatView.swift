//
//  AssistantChatView.swift
//  Hospitaly
//
//  Created by DIMAS DAFFA ERNANDA on 01/01/27.
//

import SwiftUI

struct AssistantChatView: View {
    @FocusState private var isComposerFocused: Bool
    @State private var showsScrollToBottom = false
    private let bottomAnchorID = "assistant-bottom"

    let viewModel: AssistantViewModel
    let actions: AssistantActions
    let onSelectDoctor: (Doctor) -> Void
    var onOpenAppointments: (() -> Void)? = nil

    init(
        viewModel: AssistantViewModel,
        actions: AssistantActions = .preview,
        onSelectDoctor: @escaping (Doctor) -> Void,
        onOpenAppointments: (() -> Void)? = nil
    ) {
        self.viewModel = viewModel
        self.actions = actions
        self.onSelectDoctor = onSelectDoctor
        self.onOpenAppointments = onOpenAppointments
    }

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) {
                    ForEach(viewModel.messages) { message in
                        messageRow(message)
                            .id(message.id)
                    }

                    if viewModel.showsStarterPrompts {
                        starterPrompts
                    }

                    if viewModel.isThinking {
                        LoadingStateView("Care Assistant is thinking…")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.vertical, 4)
                            .id("thinking")
                    }

                    Color.clear
                        .frame(height: 1)
                        .id(bottomAnchorID)
                }
                .frame(maxWidth: 540)
                .padding(16)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .background { Theme.roseCanvas.ignoresSafeArea() }
            .onScrollGeometryChange(for: Bool.self) { geometry in
                let distanceFromBottom = geometry.contentSize.height - geometry.visibleRect.maxY
                return geometry.contentSize.height > geometry.visibleRect.height && distanceFromBottom > 120
            } action: { _, shouldShow in
                guard showsScrollToBottom != shouldShow else { return }
                withAnimation(.snappy(duration: 0.22)) {
                    showsScrollToBottom = shouldShow
                }
            }
            .overlay(alignment: .bottom) {
                if showsScrollToBottom {
                    ScrollToBottomButton {
                        withAnimation(.snappy) {
                            reader.scrollTo(bottomAnchorID, anchor: .bottom)
                        }
                    }
                    .padding(.bottom, 10)
                    .transition(.scale(scale: 0.85).combined(with: .opacity))
                }
            }
            .onChange(of: viewModel.messages.last?.id, initial: true) { _, id in
                if id != nil {
                    withAnimation(.snappy) {
                        reader.scrollTo(bottomAnchorID, anchor: .bottom)
                    }
                }
            }
            .onChange(of: viewModel.isThinking) { _, thinking in
                if thinking {
                    withAnimation(.snappy) {
                        reader.scrollTo(bottomAnchorID, anchor: .bottom)
                    }
                }
            }
        }
        .hospitalyKeyboardBackground($isComposerFocused)
        .navigationTitle("Care Assistant")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .principal) { header }
            ToolbarItem(placement: .topBarTrailing) {
                Button("New Chat", systemImage: "square.and.pencil") {
                    viewModel.reset()
                }
                .labelStyle(.iconOnly)
                .disabled(!viewModel.canReset)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { composer }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.themeSurface)
                .frame(width: 30, height: 30)
                .background(Theme.crimsonGradient, in: Circle())

            VStack(alignment: .leading, spacing: 1) {
                Text("Care Assistant")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.themeText)

                Text("Triage & Clinic FAQ • Not a Diagnosis")
                    .font(.caption2)
                    .foregroundStyle(Color.themeSecondaryText)
            }
        }
    }

    private func messageRow(_ message: AssistantMessage) -> some View {
        let outgoing = message.isFromPatient
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: 18,
            bottomLeadingRadius: outgoing ? 18 : 6,
            bottomTrailingRadius: outgoing ? 6 : 18,
            topTrailingRadius: 18
        )

        return VStack(alignment: outgoing ? .trailing : .leading, spacing: 8) {
            if !outgoing && message.triageLevel == .emergency {
                AssistantEmergencyBannerView()
            }

            Text(message.text)
                .font(.subheadline)
                .foregroundStyle(outgoing ? Color.themeSurface : Color.themeText)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background {
                    if outgoing {
                        shape.fill(Theme.crimsonGradient)
                    } else {
                        shape.fill(Color.themeSurface)
                    }
                }
                .shadow(color: Color.themeCrimsonDeep.opacity(outgoing ? 0.14 : 0.06), radius: 6, y: 2)

            if !outgoing {
                ForEach(message.recommendedDoctors) { doctor in
                    AssistantDoctorCardView(doctor: doctor) { recommended in
                        onSelectDoctor(actions.displayDoctor(recommended))
                    }
                }

                if let draft = message.bookingDraft {
                    AssistantBookingDraftCardView(
                        draft: draft,
                        status: message.draftStatus,
                        onConfirm: {
                            Task { await viewModel.confirmBooking(for: message.id, using: actions) }
                        },
                        onOpenAppointments: onOpenAppointments
                    )
                }

                if let draft = message.cancellationDraft {
                    AssistantCancellationDraftCardView(
                        draft: draft,
                        status: message.draftStatus,
                        onConfirm: {
                            Task { await viewModel.confirmCancellation(for: message.id, using: actions) }
                        },
                        onOpenAppointments: onOpenAppointments
                    )
                }

                if !message.citations.isEmpty {
                    citationRow(message.citations)
                }

                if message.needsHuman && message.triageLevel != .emergency {
                    Label("Forwarded to RS Permata Sehat admin team", systemImage: "person.badge.clock")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Color.themePendingText)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.themePendingBackground, in: Capsule())
                }

                if let disclaimer = message.disclaimer {
                    Text(disclaimer)
                        .font(.caption2)
                        .foregroundStyle(Color.themeSecondaryText)
                        .padding(.horizontal, 4)
                }
            }
        }
        .padding(outgoing ? .leading : .trailing, outgoing ? 44 : 18)
        .frame(maxWidth: .infinity, alignment: outgoing ? .trailing : .leading)
    }

    private func citationRow(_ citations: [String]) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 6) {
                ForEach(citations, id: \.self) { citation in
                    Label(shortCitation(citation), systemImage: "doc.text")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color.themeCrimsonInk)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(Color.themeGlassRose, in: Capsule())
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    private func shortCitation(_ raw: String) -> String {
        guard let slug = raw.split(separator: "#").last else { return raw }
        return slug.replacing("-", with: " ").capitalized
    }

    private var starterPrompts: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Quick Questions")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.themeSecondaryText)

            ForEach(viewModel.starterPrompts, id: \.self) { prompt in
                Button {
                    Task { await viewModel.sendPrompt(prompt, using: actions) }
                } label: {
                    HStack {
                        Text(prompt)
                            .font(.subheadline)
                            .foregroundStyle(Color.themeText)
                            .multilineTextAlignment(.leading)

                        Spacer(minLength: 8)

                        Image(systemName: "arrow.up.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.themeCrimsonInk)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 11)
                    .hospitalyPanel(cornerRadius: 16)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 4)
    }

    private var composer: some View {
        @Bindable var viewModel = viewModel

        return VStack(alignment: .leading, spacing: 6) {
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(Color.themePrimary)
            }

            HStack(alignment: .bottom, spacing: 10) {
                TextField("Describe symptoms or ask clinic FAQ…", text: $viewModel.draft, axis: .vertical)
                    .focused($isComposerFocused)
                    .lineLimit(1...4)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 10)
                    .foregroundStyle(Color.themeText)
                    .background(Color.themeGlassCanvas, in: .rect(cornerRadius: 18))
                    .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(Color.themeGlassRose) }
                    .disabled(viewModel.isThinking)

                Button {
                    Task { await viewModel.send(using: actions) }
                } label: {
                    Label("Send Message", systemImage: "arrow.up")
                        .labelStyle(.iconOnly)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.themeSurface)
                        .frame(width: 44, height: 44)
                        .background(viewModel.canSend ? Color.themeCrimsonInk : Color.themeMutedText, in: Circle())
                }
                .buttonStyle(.plain)
                .disabled(!viewModel.canSend)
            }
        }
        .frame(maxWidth: 540)
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity)
        .hospitalyActionBar()
        .overlay(alignment: .top) { Divider() }
    }
}

#Preview("Care Assistant") {
    NavigationStack {
        AssistantChatView(viewModel: AssistantViewModel(), onSelectDoctor: { _ in })
    }
    .tint(Color.themePrimary)
}

#Preview("Triage & Emergency") {
    NavigationStack {
        AssistantChatView(
            viewModel: AssistantViewModel(messages: AssistantMessage.sampleTriageConversation),
            onSelectDoctor: { _ in }
        )
    }
    .tint(Color.themePrimary)
}

#Preview("Booking & Cancellation Drafts") {
    NavigationStack {
        AssistantChatView(
            viewModel: AssistantViewModel(messages: AssistantMessage.sampleDraftConversation),
            onSelectDoctor: { _ in },
            onOpenAppointments: {}
        )
    }
    .tint(Color.themePrimary)
}
