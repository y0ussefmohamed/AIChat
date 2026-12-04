//
//  OnboardingCommunityRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol OnboardingCommunityRouter {
    func showOnboardingColorView()
}
extension OnboardingRouter: OnboardingCommunityRouter { }
