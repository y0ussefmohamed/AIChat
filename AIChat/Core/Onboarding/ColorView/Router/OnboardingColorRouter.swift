//
//  OnboardingColorRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import SwiftUI

@MainActor
protocol OnboardingColorRouter {
    func showOnboardingAvatarTypeView(selectedColor: Color)
    func showOnboardingCompletedView(selectedColor: Color, defaultCharacter: String?)
}
extension OnboardingRouter: OnboardingColorRouter { }
