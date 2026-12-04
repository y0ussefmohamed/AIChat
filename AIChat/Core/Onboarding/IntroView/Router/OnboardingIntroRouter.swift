//
//  OnboardingIntroRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol OnboardingIntroRouter {
    func showOnboardingCommunityView()
    func showOnboardingColorView()
}
extension OnboardingRouter: OnboardingIntroRouter { }
