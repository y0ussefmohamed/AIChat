//
//  ChatRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol ChatRouter {
    func showDialog(dialog: AnyAppAlert)
    func showProfileModal(avatar: Avatar)
    func showAlert(alert: AnyAppAlert)
    func dismissScreen()
}
extension CoreRouter: ChatRouter { }
