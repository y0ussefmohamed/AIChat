//
//  OnboardingColorRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import SwiftUI

@MainActor
protocol OnboardingColorRouter {
    func showOnboardingCompletedView(selectedColor: Color)
}
extension OnboardingRouter: OnboardingColorRouter { }
