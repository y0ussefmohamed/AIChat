//
//  OnboardingIntroViewModel.swift
//  AIChat
//
//  Created by Youssef Mohamed on 05/03/2026.
//

import SwiftUI

@MainActor
protocol OnboardingIntroRouter {
    func showOnboardingCommunityView()
    func showOnboardingColorView()
}
extension CoreRouter: OnboardingIntroRouter { }

@MainActor
@Observable
class OnboardingIntroViewModel {
    private let interactor: OnboardingIntroInteractor
    private let router: OnboardingIntroRouter

    init(interactor: OnboardingIntroInteractor, router: OnboardingIntroRouter) {
        self.interactor = interactor
        self.router = router
    }

    func onContinueButtonPressed() {
        interactor.trackEvent(event: OnboardingIntroViewEvent.continueButtonPressed)
        if interactor.activeTests.onboardingCommunityTest {
            router.showOnboardingCommunityView()
        } else {
            router.showOnboardingColorView()
        }
    }
}

extension OnboardingIntroViewModel {
    enum OnboardingIntroViewEvent: LoggableEvent {
        case continueButtonPressed

        var eventName: String {
            switch self {
            case .continueButtonPressed:
                return "OnboardingIntroView_Continue_Pressed"
            }
        }

        var parameters: [String: Any]? {
            nil
        }

        var type: LogType {
            .analytic
        }
    }
}
