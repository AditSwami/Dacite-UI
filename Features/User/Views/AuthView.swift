//
//  AuthView.swift
//  Dacite-UI
//
//  The sign-in / create-account page. RootView shows it whenever UserStore.user is nil.
//  Display only: the rules live in AuthForm, the server calls in UserStore.
//

import SwiftUI

struct AuthView: View {
    private enum Field { case username, password, confirm }

    @Environment(UserStore.self) private var store
    @Environment(SessionCoordinator.self) private var session
    @State private var form = AuthForm()
    @FocusState private var focus: Field?

    var body: some View {
        Form {
            Section {
                header
                    .listRowInsets(.init(top: 48, leading: 4, bottom: 12, trailing: 4))
                Picker("Mode", selection: $form.mode) {
                    ForEach(AuthForm.Mode.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .listRowInsets(.init())
                .sensoryFeedback(.selection, trigger: form.mode)
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            Section {
                fields
            } footer: {
                // In the footer, not a row: rows get clipped to the section's rounded shape.
                VStack(alignment: .leading, spacing: 20) {
                    message
                    Button(action: submit) {
                        ZStack {
                            Text(form.mode.rawValue).opacity(store.isAuthenticating ? 0 : 1)
                            if store.isAuthenticating { ProgressView().tint(Theme.onAccent) }
                        }
                    }
                    .buttonStyle(.primary)
                    .disabled(!form.canSubmit || store.isAuthenticating)
                    .padding(.horizontal, -20)
                }
                .padding(.top, 30)
            }
            .daciteRows()
        }
        .daciteListStyle()
        .scrollDismissesKeyboard(.interactively)
        .scrollBounceBehavior(.basedOnSize)
        .disabled(store.isAuthenticating)
        .animation(.snappy, value: form.mode)
        .onChange(of: form.mode) { store.clearAuthError() }
        .onChange(of: form.username) { store.clearAuthError() }
        .onChange(of: form.password) { store.clearAuthError() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Dacite")
                .font(.subheadline.weight(.semibold))
                .textCase(.uppercase)
                .foregroundStyle(Theme.accentText)
            Text(form.mode.title)
                .font(.largeTitle.bold())
                .foregroundStyle(Theme.textPrimary)
                .contentTransition(.opacity)
            Text(form.mode.subtitle)
                .font(.body)
                .foregroundStyle(Theme.textSecondary)
                .contentTransition(.opacity)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var fields: some View {
        TextField("Username", text: $form.username)
            .textContentType(.username)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .focused($focus, equals: .username)
            .submitLabel(.next)
            .onSubmit { focus = .password }
        SecureField("Password", text: $form.password)
            .textContentType(form.mode == .signIn ? .password : .newPassword)
            .focused($focus, equals: .password)
            .submitLabel(form.mode == .signIn ? .go : .next)
            .onSubmit { form.mode == .signIn ? submit() : (focus = .confirm) }
        if form.mode == .signUp {
            SecureField("Confirm Password", text: $form.confirmPassword)
                .textContentType(.newPassword)
                .focused($focus, equals: .confirm)
                .submitLabel(.go)
                .onSubmit(submit)
        }
    }

    @ViewBuilder private var message: some View {
        if let error = store.authError {
            MessageLabel(text: error)
        } else if let hint = form.validationHint {
            MessageLabel(text: hint, kind: .hint)
        }
    }

    private func submit() {
        focus = nil
        Task { await session.submit(form) }
    }
}
