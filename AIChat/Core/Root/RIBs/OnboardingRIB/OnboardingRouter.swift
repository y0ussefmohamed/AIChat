//
//  OnboardingRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation
import SwiftUI
import JoeRouting

@MainActor
struct OnboardingRouter: GlobalRouter {
    let router: Router
    let builder: OnboardingBuilder

    // MARK: Segues

    func showSignInSheet(onDidSignIn: ((Bool) -> Void)?) {
        router.showScreen(segueOption: .sheet) { router in
            builder.signInView(router: router, onDidSignIn: onDidSignIn)
        }
    }

    func showOnboardingIntroView() {
        router.showScreen(segueOption: .push) { router in
            builder.onboardingIntroView(router: router)
        }
    }

    func showOnboardingCommunityView() {
        router.showScreen(segueOption: .push) { router in
            builder.onboardingCommunityView(router: router)
        }
    }

    func showOnboardingColorView() {
        router.showScreen(segueOption: .push) { router in
            builder.onboardingColorView(router: router)
        }
    }

    func showOnboardingAvatarTypeView(selectedColor: Color) {
        router.showScreen(segueOption: .push) { router in
            builder.onboardingAvatarTypeView(router: router, selectedColor: selectedColor)
        }
    }

    func showOnboardingCompletedView(selectedColor: Color, defaultCharacter: String?) {
        router.showScreen(segueOption: .push) { router in
            builder.onboardingCompletedView(router: router,
                                            selectedColor: selectedColor,
                                            defaultCharacter: defaultCharacter)
        }
    }
}
