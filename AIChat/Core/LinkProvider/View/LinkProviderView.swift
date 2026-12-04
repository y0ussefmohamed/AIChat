//
//  LinkProviderView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 11/03/2026.
//

import SwiftUI
import AuthenticationServices

struct LinkProviderView: View {
    @State var presenter: LinkProviderPresenter

    var body: some View {
        VStack(spacing: 24) {
            viewHeader
            textFields

            Text(presenter.usageOption.ctaButtonTitle)
                .callToActionButton()
                .styledButton(.pressable) {
                    presenter.signingActionMethod()
                }
                .accessibilityIdentifier(AccessibilityID.Account.submit)

            HStack {
                VStack {
                    Divider()
                }
                Text("OR")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                VStack {
                    Divider()
                }
            }
            .padding(.vertical, 8)

            SignInWithAppleButton(presenter.usageOptionAppleLabel) { _ in
                // No logic requested
            } onCompletion: { _ in
                // No logic requested
            }
            .styledButton(.pressable) {
                presenter.onSignInApple()
            }
            .signInWithAppleButtonStyle(.black)
            .frame(height: 50)
            .cornerRadius(10)
            .accessibilityIdentifier(AccessibilityID.Account.apple)

            Spacer()

            HStack(spacing: 4) {
                Text(presenter.usageOption == .createAccount ? "Already have an account?" : "Don't have an account?")
                    .foregroundStyle(.secondary)

                Text(presenter.usageOption == .createAccount ? "Log In" : "Create Account")
                    .underline()
                    .fontWeight(.bold)
                    .styledButton(.plain) {
                        withAnimation(.default) {
                            presenter.onSwitchModePressed()
                        }
                    }
                    .accessibilityIdentifier(AccessibilityID.Account.switchMode)
            }
            .font(.footnote)
        }
        .screenAppearAnalytics(viewName: "LinkProviderView")
        .padding(24)
    }

    private var viewHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(presenter.usageOption.title)
                .accessibilityIdentifier(AccessibilityID.Account.title)
                .font(.title.bold())
            VStack(alignment: .leading, spacing: 0) {
                Text("Don't Lose Your Data!")
                Text("Connect to an SSO Provider to \(presenter.usageOption == .signIn ? "Sign In to" : "Save") Your Account")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 40)
    }

    private var textFields: some View {
        Group {
            VStack(spacing: 16) {
                if presenter.usageOption == .createAccount {
                    CustomTextField(text: $presenter.fullName, placeholder: "Full Name", icon: "person", accessibilityIdentifier: AccessibilityID.Account.fullName)
                }
                CustomTextField(text: $presenter.email, placeholder: "Email", icon: "envelope", accessibilityIdentifier: AccessibilityID.Account.email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)

                passwordField
            }
        }
    }

    private var passwordField: some View {
        HStack {
            Image(systemName: "lock")
                .foregroundStyle(.secondary)

            Group {
                if presenter.isPasswordVisible {
                    TextField("Password", text: $presenter.password)
                        .accessibilityIdentifier(AccessibilityID.Account.password)
                } else {
                    SecureField("Password", text: $presenter.password)
                        .accessibilityIdentifier(AccessibilityID.Account.password)
                }
            }

            Button {
                presenter.isPasswordVisible.toggle()
            } label: {
                Image(systemName: presenter.isPasswordVisible ? "eye.slash" : "eye")
                    .foregroundStyle(.secondary)
            }
            .accessibilityIdentifier(AccessibilityID.Account.passwordVisibility)
            .accessibilityLabel(presenter.isPasswordVisible ? "Hide password" : "Show password")
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

#Preview("Create Account") {
    let container = DevPreview.shared.container
    let logManager = LogManager(services: [ConsoleService()])
    container.register(LogManager.self, service: logManager)
    container.register(AuthManager.self, service: AuthManager(service: MockAuthService(user: nil)))
    container.register(UserManager.self, service: UserManager(services: MockUserServicesContainer(user: nil)))
    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))

    return GlobalRouterView { router in
        coreBuilder.createAccountView(router: router)
    }
    .previewEnvironment()
    .environment(logManager)
}

#Preview("Sign In") {
    let container = DevPreview.shared.container
    let logManager = LogManager(services: [ConsoleService()])
    container.register(LogManager.self, service: logManager)
    container.register(AuthManager.self, service: AuthManager(service: MockAuthService(user: .mock())))
    container.register(UserManager.self, service: UserManager(services: MockUserServicesContainer(user: .mock)))
    let onboardingBuilder = OnboardingBuilder(interactor: OnboardingInteractor(container: container))

    return GlobalRouterView { router in
        onboardingBuilder.signInView(router: router, onDidSignIn: nil)
    }
    .previewEnvironment()
    .environment(logManager)
}
