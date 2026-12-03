//
//  ProfileRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol ProfileRouter {
    func showSettingsView()
    func showCreateAvatarView(onDidCreateAvatar: (() -> Void)?)
    func showChatView(avatarId: String)
    func showAlert(alert: AnyAppAlert)
}
extension CoreRouter: ProfileRouter { }
