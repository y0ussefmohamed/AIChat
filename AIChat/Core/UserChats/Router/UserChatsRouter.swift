//
//  UserChatsRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
protocol UserChatsRouter {
    func showChatView(avatarId: String)
}
extension CoreRouter: UserChatsRouter { }
