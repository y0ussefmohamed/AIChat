//
//  OnboardingCommunityViewModel.swift
//  AIChat
//
//  Created by Youssef Mohamed on 29/09/2026.
//

import SwiftUI

@MainActor
protocol OnboardingCommunityRouter {
    func showOnboardingColorView()
}
extension CoreRouter: OnboardingCommunityRouter { }

@MainActor
@Observable
class OnboardingCommunityViewModel {
    private let interactor: OnboardingCommunityInteractor
    private let router: OnboardingCommunityRouter

    init(interactor: OnboardingCommunityInteractor, router: OnboardingCommunityRouter) {
        self.interactor = interactor
        self.router = router
    }

    func onContinueButtonPressed() {
        interactor.trackEvent(event: OnboardingCommunityViewEvent.continueButtonPressed)
        router.showOnboardingColorView()
    }
}

extension OnboardingCommunityViewModel {
    enum OnboardingCommunityViewEvent: LoggableEvent {
        case continueButtonPressed

        var eventName: String {
            switch self {
            case .continueButtonPressed:
                return "OnboardingCommunityView_Continue_Pressed"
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
