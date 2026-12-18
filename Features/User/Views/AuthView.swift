//
//  AuthView.swift
//  Dacite-UI
//
//  The sign-in / create-account page. RootView shows it whenever UserStore.user is nil.
//  Built from stock controls: a Form, a segmented Picker (Liquid Glass on iOS 26+),
//  and plain TextField / SecureField rows.
//

import SwiftUI

struct AuthView: View {
    enum Mode: String, CaseIterable, Identifiable {
        case signIn = "Sign In"
        case signUp = "Create Account"
        var id: Self { self }

        var title: String { self == .signIn ? "Welcome back" : "Create your account" }
        var subtitle: String {
            self == .signIn ? "Sign in to pick up today’s focus." : "One place for your goals and the tasks that move them."
        }
    }

    private enum Field { case username, password, confirm }

    @Environment(UserStore.self) private var store

    // UI-only state: drafts live in the view until the user submits.
    @State private var mode: Mode = .signIn
    @State private var username = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @FocusState private var focus: Field?

    var body: some View {
        Form {
            Section {
                header
                    .listRowInsets(.init(top: 48, leading: 4, bottom: 12, trailing: 4))
                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .listRowInsets(.init())
                .sensoryFeedback(.selection, trigger: mode)
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            Section {
                fields
            } footer: {
                // In the footer, not a row: rows get clipped to the section's rounded shape.
                // Sits right under the fields, so the keyboard never covers it.
                VStack(alignment: .leading, spacing: 20) {
                    message
                    Button(action: submit) {
                        ZStack {
                            Text(mode.rawValue).opacity(store.isAuthenticating ? 0 : 1)
                            if store.isAuthenticating { ProgressView().tint(Theme.onAccent) }
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!canSubmit || store.isAuthenticating)
                    .padding(.horizontal, -20)
                }
                .padding(.top, 4)
            }
            .daciteRows()
        }
        .daciteListStyle()
        .scrollDismissesKeyboard(.interactively)
        .scrollBounceBehavior(.basedOnSize)
        .disabled(store.isAuthenticating)
        .animation(.snappy, value: mode)
        .onChange(of: mode) {
            store.clearAuthError()
            confirmPassword = ""
        }
        .onChange(of: username) { store.clearAuthError() }
        .onChange(of: password) { store.clearAuthError() }
    }

    // MARK: - Pieces

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("DACITE")
                .font(.caption.weight(.semibold))
                .tracking(1.2)
                .foregroundStyle(Theme.accentText)
            Text(mode.title)
                .font(.title.bold())
                .foregroundStyle(Theme.textPrimary)
                .contentTransition(.opacity)
            Text(mode.subtitle)
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .contentTransition(.opacity)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Plain Form rows: the list draws the grouping, separators and row height.
    @ViewBuilder private var fields: some View {
        TextField("Username", text: $username)
            .textContentType(.username)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .focused($focus, equals: .username)
            .submitLabel(.next)
            .onSubmit { focus = .password }
        SecureField("Password", text: $password)
            .textContentType(mode == .signIn ? .password : .newPassword)
            .focused($focus, equals: .password)
            .submitLabel(mode == .signIn ? .go : .next)
            .onSubmit { mode == .signIn ? submit() : (focus = .confirm) }
        if mode == .signUp {
            SecureField("Confirm Password", text: $confirmPassword)
                .textContentType(.newPassword)
                .focused($focus, equals: .confirm)
                .submitLabel(.go)
                .onSubmit(submit)
        }
    }

    /// Shown as the fields section's footer, the standard place for form hints and errors.
    @ViewBuilder private var message: some View {
        if let error = store.authErrorMessage {
            Label(error, systemImage: "exclamationmark.circle")
                .foregroundStyle(Theme.bad)
        } else if let hint = validationHint {
            Text(hint)
        }
    }

    // MARK: - Validation (matches the backend: username 3–50, password 8+)

    private var trimmedUsername: String { username.trimmingCharacters(in: .whitespaces) }

    private var validationHint: String? {
        guard mode == .signUp else { return nil }
        if !trimmedUsername.isEmpty && trimmedUsername.count < 3 { return "Usernames need at least 3 characters." }
        if !password.isEmpty && password.count < 8 { return "Passwords need at least 8 characters." }
        if !confirmPassword.isEmpty && confirmPassword != password { return "Passwords don’t match." }
        return nil
    }

    private var canSubmit: Bool {
        switch mode {
        case .signIn:
            !trimmedUsername.isEmpty && !password.isEmpty
        case .signUp:
            (3...50).contains(trimmedUsername.count) && password.count >= 8 && confirmPassword == password
        }
    }

    private func submit() {
        guard canSubmit else { return }
        focus = nil
        Task {
            switch mode {
            case .signIn: await store.signIn(username: trimmedUsername, password: password)
            case .signUp: await store.signUp(username: trimmedUsername, password: password)
            }
        }
    }
}

/// The design's primary button: 44 pt, accent fill, radius 10. Dims when pressed or disabled.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Theme.onAccent)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Theme.accent, in: .rect(cornerRadius: 10))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.4)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
