//
//  CoreRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation
import SwiftUI
import JoeRouting


struct CoreRouterView<Content: View>: View {
    let content: (any Router) -> Content

    init(@ViewBuilder content: @escaping (any Router) -> Content) {
        self.content = content
    }

    var body: some View {
        RouterView { router in
            content(router)
        }
    }
}

@MainActor
struct CoreRouter {
    let router: Router
    let coreBuilder: CoreBuilder

    // MARK: Segues

    func dismissScreen() {
        router.dismissScreen()
    }

    func showCategoryListView(delegate: CategoryListViewDelegate) {
        router.showScreen(segueOption: .push) { router in
            coreBuilder.categoryListView(router: router, delegate: delegate)
        }
    }

    func showChatView(avatarId: String) {
        router.showScreen(segueOption: .push) { router in
            coreBuilder.chatView(router: router, avatarId: avatarId)
        }
    }

    func showSignInSheet(onDidSignIn: ((Bool) -> Void)?) {
        router.showScreen(segueOption: .sheet) { router in
            coreBuilder.signInView(router: router, onDidSignIn: onDidSignIn)
        }
    }

    func showDevSettings() {
        router.showScreen(segueOption: .sheet) { router in
            coreBuilder.devSettingsView(router: router)
        }
    }

    func showSettingsView(onDismiss: (@MainActor () -> Void)? = nil) {
        router.showScreen(segueOption: .sheet, onDismiss: onDismiss) { router in
            coreBuilder.settingsView(router: router)
        }
    }

    func showCreateAccountView() {
        router.showScreen(segueOption: .sheet) { router in
            coreBuilder.createAccountView(router: router)
        }
    }

    func showCreateAvatarView(onDismiss: (@MainActor () -> Void)? = nil) {
        router.showScreen(segueOption: .fullScreenCover, onDismiss: onDismiss) { router in
            coreBuilder.createAvatarView(router: router)
        }
    }

    func showOnboardingIntroView() {
        router.showScreen(segueOption: .push) { router in
            coreBuilder.onboardingIntroView(router: router)
        }
    }

    func showOnboardingColorView() {
        router.showScreen(segueOption: .push) { router in
            coreBuilder.onboardingColorView(router: router)
        }
    }

    func showOnboardingCommunityView() {
        router.showScreen(segueOption: .push) { router in
            coreBuilder.onboardingCommunityView(router: router)
        }
    }

    func showOnboardingCompletedView(selectedColor: Color) {
        router.showScreen(segueOption: .push) { router in
            coreBuilder.onboardingCompletedView(router: router, selectedColor: selectedColor)
        }
    }

    func showAboutView() {
        router.showScreen(segueOption: .push) { router in
            coreBuilder.aboutView(router: router)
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

    func dismissModal() {
        router.dismissModal()
    }

    // MARK: Alerts

    func showAlert(alert: AnyAppAlert) {
        router.showAlert(.alert, title: alert.title, subtitle: alert.subtitle, buttons: alert.buttons)
    }

    func showDialog(dialog: AnyAppAlert) {
        router.showAlert(.confirmationDialog, title: dialog.title, subtitle: dialog.subtitle, buttons: dialog.buttons)
    }

    func dismissAlert() {
        router.dismissAlert()
    }
}
