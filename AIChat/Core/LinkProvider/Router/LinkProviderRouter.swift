//
//  LinkProviderRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol LinkProviderRouter {
    func dismissScreen()
    func showAlert(alert: AnyAppAlert)
}
extension CoreRouter: LinkProviderRouter { }
extension OnboardingRouter: LinkProviderRouter { }
