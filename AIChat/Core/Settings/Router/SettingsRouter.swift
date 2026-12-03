//
//  SettingsRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol SettingsRouter {
    func showCreateAccountView()
    func showRatingModal(onYesPressed: @escaping () -> Void)
    func showAlert(alert: AnyAppAlert)
    func dismissScreen()
}
extension CoreRouter: SettingsRouter { }
