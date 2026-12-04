//
//  WelcomeView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/03/2026.
//

import SwiftUI

struct WelcomeView: View {
    @State var presenter: WelcomePresenter

    var body: some View {
        VStack {
            ImageLoaderView(imageUrlString: presenter.imageName)
                .ignoresSafeArea()

            titleSection
                .padding(.top, 16)

            ctaButtons

            policyLinks
                .foregroundStyle(.accent)
        }
        .screenAppearAnalytics(viewName: "WelcomeView")
    }
}

// MARK: - Sub Views
extension WelcomeView {
    private var titleSection: some View {
        VStack {
            Text("AI Chat 📱")
                .accessibilityIdentifier(AccessibilityID.Welcome.title)
                .font(Font.title.bold())
                .foregroundStyle(.black)

            Text("OpenAI Chatbots with SwiftUI")
                .font(Font.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var ctaButtons: some View {
        VStack {
            Button(action: presenter.onGetStartedPressed) {
                Text("Get Started")
                    .callToActionButton()
            }
            .accessibilityIdentifier(AccessibilityID.Welcome.getStarted)
            .padding(.vertical, 8)
            .padding(.horizontal, 16)

            Text("Already have an account? Sign in.")
                .underline()
                .font(.body)
                .padding(8)
                .tappableBackground()
                .styledButton {
                    presenter.onSignInPressed()
                }
                .accessibilityIdentifier(AccessibilityID.Welcome.signIn)
        }
    }

    private var policyLinks: some View {
        HStack {
            Link(destination: Constants.termsOfServiceURL) {
                Text("Terms of Service")
            }
            .accessibilityIdentifier(AccessibilityID.Welcome.terms)
            .simultaneousGesture(TapGesture().onEnded {
                presenter.onTermsOfServicePressed()
            })

            Circle()
                .frame(width: 4, height: 4)

            Link(destination: Constants.privacyPolicyURL) {
                Text("Privacy Policy")
            }
            .accessibilityIdentifier(AccessibilityID.Welcome.privacy)
            .simultaneousGesture(TapGesture().onEnded {
                presenter.onPrivacyPolicyPressed()
            })
        }
    }
}

#Preview {
    let container = DevPreview.shared.container
    let logManager = LogManager(services: [ConsoleService()])
    container.register(LogManager.self, service: logManager)
    let builder = OnboardingBuilder(interactor: OnboardingInteractor(container: container))

    return GlobalRouterView { router in
        builder.welcomeView(router: router)
    }
    .previewEnvironment()
    .environment(logManager)
}
