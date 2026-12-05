//
//  ExploreRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol ExploreRouter {
    func showCategoryListView(delegate: CategoryListViewDelegate)
    func showChatView(avatarId: String)
    func showDevSettings()
    func showCreateAccountView()
    func showCreateAvatarView(onDismiss: (@MainActor () -> Void)?)
    func showPushNotificationModal(onEnablePressed: @escaping () -> Void)
    func showAlert(alert: AnyAppAlert)
}
extension CoreRouter: ExploreRouter { }
