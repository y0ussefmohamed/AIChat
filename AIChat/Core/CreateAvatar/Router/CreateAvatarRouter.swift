//
//  CreateAvatarRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol CreateAvatarRouter {
    func dismissScreen()
    func showAlert(alert: AnyAppAlert)
}
extension CoreRouter: CreateAvatarRouter { }
