//
//  CategoryListRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol CategoryListRouter {
    func showAlert(alert: AnyAppAlert)
    func showChatView(avatarId: String)
}
extension CoreRouter: CategoryListRouter { }
