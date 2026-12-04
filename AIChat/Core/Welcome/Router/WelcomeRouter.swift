//
//  WelcomeRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol WelcomeRouter {
    func showSignInSheet(onDidSignIn: ((Bool) -> Void)?)
    func showOnboardingIntroView()
}
extension OnboardingRouter: WelcomeRouter { }
