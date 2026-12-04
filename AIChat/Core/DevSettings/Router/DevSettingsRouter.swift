//
//  DevSettingsRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol DevSettingsRouter {
    func dismissScreen()
    func showAlert(alert: AnyAppAlert)
    func showAboutView()
}
extension CoreRouter: DevSettingsRouter { }
