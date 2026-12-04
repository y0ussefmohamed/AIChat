//
//  OnboardingCompletedRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol OnboardingCompletedRouter {
    func showAlert(alert: AnyAppAlert)
}
extension OnboardingRouter: OnboardingCompletedRouter { }
