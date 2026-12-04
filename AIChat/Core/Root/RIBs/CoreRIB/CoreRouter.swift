//
//  CoreRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation
import SwiftUI
import JoeRouting

@MainActor
struct CoreRouter: GlobalRouter {
    let router: Router
    let builder: CoreBuilder

    // MARK: Segues

    func showCategoryListView(delegate: CategoryListViewDelegate) {
        router.showScreen(segueOption: .push) { router in
            builder.categoryListView(router: router, delegate: delegate)
        }
    }

    func showChatView(avatarId: String) {
        router.showScreen(segueOption: .push) { router in
            builder.chatView(router: router, avatarId: avatarId)
        }
    }

    func showDevSettings() {
        router.showScreen(segueOption: .sheet) { router in
            builder.devSettingsView(router: router)
        }
    }

    func showSettingsView(onDismiss: (@MainActor () -> Void)? = nil) {
        router.showScreen(segueOption: .sheet, onDismiss: onDismiss) { router in
            builder.settingsView(router: router)
        }
    }

    func showCreateAccountView() {
        router.showScreen(segueOption: .sheet) { router in
            builder.createAccountView(router: router)
        }
    }

    func showCreateAvatarView(onDismiss: (@MainActor () -> Void)? = nil) {
        router.showScreen(segueOption: .fullScreenCover, onDismiss: onDismiss) { router in
            builder.createAvatarView(router: router)
        }
    }

    func showAboutView() {
        router.showScreen(segueOption: .push) { router in
            builder.aboutView(router: router)
        }
    }

    // MARK: Modals

    func showPushNotificationModal(onEnablePressed: @escaping () -> Void) {
        router.showModal {
            CustomModalView(
                title: "Enable Notifications",
                subtitle: "Turn on push notifications to stay updated with important alerts and reminders.",
                primaryButtonTitle: "Enable",
                primaryButtonAction: {
                    router.dismissModal()
                    onEnablePressed()
                },
                secondaryButtonTitle: "Not Now",
                secondaryButtonAction: {
                    router.dismissModal()
                },
                accessibilityIdentifier: AccessibilityID.Modal.notifications
            )
        }
    }

    func showProfileModal(avatar: Avatar) {
        router.showModal {
            ProfileModalView(
                imageName: avatar.profileImageName,
                title: avatar.name,
                subtitle: avatar.characterDescription,
                onXMarkPressed: router.dismissModal
            )
        }
    }

    func showRatingModal(onYesPressed: @escaping () -> Void) {
        router.showModal {
            CustomModalView(
                title: "Are you enjoying AIChat?",
                subtitle: "We'd love to hear your feedback",
                primaryButtonTitle: "YES!",
                primaryButtonAction: {
                    router.dismissModal()
                    onYesPressed()
                },
                secondaryButtonTitle: "Not Yet",
                secondaryButtonAction: {
                    router.dismissModal()
                },
                accessibilityIdentifier: AccessibilityID.Modal.rating
            )
        }
    }
}
