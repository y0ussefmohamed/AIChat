//
//  WelcomeViewModel.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/03/2026.
//

import SwiftUI

@MainActor
protocol WelcomeRouter {
    func showSignInSheet(onDidSignIn: ((Bool) -> Void)?)
    func showOnboardingIntroView()
}
extension CoreRouter: WelcomeRouter {}

@MainActor
@Observable
class WelcomeViewModel {
    private let interactor: WelcomeInteractor
    private let router: WelcomeRouter
    let imageName: String

    init(interactor: WelcomeInteractor, router: WelcomeRouter, imageName: String = Constants.randomImage) {
        self.interactor = interactor
        self.router = router
        self.imageName = imageName
    }

    func onGetStartedPressed() {
        interactor.trackEvent(event: WelcomeViewEvent.getStartedPressed)
        router.showOnboardingIntroView()
    }

    func onSignInPressed() {
        interactor.trackEvent(event: WelcomeViewEvent.signInPressed)
        router.showSignInSheet { [weak self] isNewUser in
            self?.handleDidSignIn(isNewUser: isNewUser)
        }
    }

    func onTermsOfServicePressed() {
        interactor.trackEvent(event: WelcomeViewEvent.termsOfServicePressed)
    }

    func onPrivacyPolicyPressed() {
        interactor.trackEvent(event: WelcomeViewEvent.privacyPolicyPressed)
    }

    private func handleDidSignIn(isNewUser: Bool) {
        interactor.trackEvent(event: WelcomeViewEvent.signInCompleted(isNewUser: isNewUser))
        if !isNewUser {
            interactor.updateAppState(showTabBar: true)
        }
    }
}

extension WelcomeViewModel {
    enum WelcomeViewEvent: LoggableEvent {
        case getStartedPressed
        case signInPressed
        case termsOfServicePressed
        case privacyPolicyPressed
        case signInCompleted(isNewUser: Bool)

        var eventName: String {
            switch self {
            case .getStartedPressed:
                return "WelcomeView_GetStarted_Pressed"
            case .signInPressed:
                return "WelcomeView_SignIn_Pressed"
            case .termsOfServicePressed:
                return "WelcomeView_TermsOfService_Pressed"
            case .privacyPolicyPressed:
                return "WelcomeView_PrivacyPolicy_Pressed"
            case .signInCompleted:
                return "WelcomeView_SignInCompleted_Success"
            }
        }

        var parameters: [String: Any]? {
            switch self {
            case .signInCompleted(isNewUser: let isNewUser):
                return isNewUser.asEventParameter(key: "is_new_user")
            default:
                return nil
            }
        }

        var type: LogType {
            .analytic
        }
    }
}
