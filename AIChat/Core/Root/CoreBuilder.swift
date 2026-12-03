//
//  CoreBuilder.swift
//  AIChat
//
//  Created by Youssef Mohamed on 01/12/2026.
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

    func showSettingsView() {
        router.showScreen(segueOption: .sheet) { router in
            coreBuilder.settingsView(router: router)
        }
    }

    func showCreateAccountView() {
        router.showScreen(segueOption: .sheet) { router in
            coreBuilder.createAccountView(router: router)
        }
    }

    func showCreateAvatarView(onDidCreateAvatar: (() -> Void)? = nil) {
        router.showScreen(segueOption: .fullScreenCover) { router in
            coreBuilder.createAvatarView(router: router, onDidCreateAvatar: onDidCreateAvatar)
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

@MainActor
struct CoreBuilder {
    let interactor: CoreInteractor

    func appView() -> some View {
        AppView(
            viewModel: AppViewModel(interactor: interactor),
            tabBarView: tabBarView,
            welcomeView: {
                CoreRouterView { router in
                    welcomeView(router: router)
                }
                .asAnyView()
            }
        )
    }

    func tabBarView() -> AnyView {
        TabBarView(
            tabs: [
                TabBarScreen(
                    tag: .explore,
                    labelTitle: "Explore",
                    labelSystemImage: "eyes",
                    screenView: { _ in
                        CoreRouterView { router in
                            exploreView(router: router)
                        }
                        .asAnyView()
                    }
                ),
                TabBarScreen(
                    tag: .chats,
                    labelTitle: "Chats",
                    labelSystemImage: "message",
                    screenView: { selectedTab in
                        CoreRouterView { router in
                            userChatsView(router: router, selectedTab: selectedTab)
                        }
                        .asAnyView()
                    }
                ),
                TabBarScreen(
                    tag: .profile,
                    labelTitle: "Profile",
                    labelSystemImage: "person.fill",
                    screenView: { _ in
                        CoreRouterView { router in
                            profileView(router: router)
                        }
                        .asAnyView()
                    }
                )
            ]
        )
        .asAnyView()
    }

    func welcomeView(router: Router) -> AnyView {
        WelcomeView(
            viewModel: WelcomeViewModel(
                interactor: interactor,
                router: CoreRouter(
                    router: router,
                    coreBuilder: self
                )
            )
        )
        .asAnyView()
    }

    func exploreView(router: Router) -> AnyView {
        ExploreView(
            viewModel:
                ExploreViewModel(
                    interactor: interactor,
                    router: CoreRouter(
                        router: router,
                        coreBuilder: self
                    )
                )
        )
        .asAnyView()
    }

    func categoryListView(router: Router, delegate: CategoryListViewDelegate) -> AnyView {
        CategoryListView(
            viewModel: CategoryListViewModel(interactor: interactor, router: CoreRouter(router: router, coreBuilder: self)),
            delegate: delegate
        )
        .asAnyView()
    }

    func chatView(router: Router, avatarId: String) -> AnyView {
        ChatView(
            viewModel: ChatViewModel(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self),
                avatarId: avatarId
            )
        )
        .asAnyView()
    }

    func createAvatarView(router: Router, onDidCreateAvatar: (() -> Void)? = nil) -> AnyView {
        CreateAvatarView(
            viewModel: CreateAvatarViewModel(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self),
                onDidCreateAvatar: onDidCreateAvatar
            )
        )
        .asAnyView()
    }

    func profileView(router: Router) -> AnyView {
        ProfileView(
            viewModel: ProfileViewModel(
                interactor: interactor,
                router: CoreRouter(
                    router: router,
                    coreBuilder: self
                )
            )
        )
        .asAnyView()
    }

    func settingsView(router: Router) -> AnyView {
        SettingsView(
            viewModel: SettingsViewModel(
                interactor: interactor,
                router: CoreRouter(
                    router: router,
                    coreBuilder: self
                )
            )
        )
        .asAnyView()
    }

    func userChatsView(router: Router, selectedTab: Binding<AppTap>) -> AnyView {
        UserChatsView(
            viewModel: UserChatsViewModel(
                interactor: interactor,
                router: CoreRouter(
                    router: router,
                    coreBuilder: self
                )
            ),
            selectedTab: selectedTab,
            chatRowCellView: chatRowCellView
        )
        .asAnyView()
    }

    func chatRowCellView(delegate: ChatRowCellViewDelegate) -> AnyView {
        ChatRowCellViewBuilder(
            viewModel: ChatRowCellViewModel(
                interactor: interactor,
                chatId: delegate.chatId,
                avatarId: delegate.avatarId
            )
        )
        .asAnyView()
    }

    func createAccountView(router: Router) -> AnyView {
        LinkProviderView(
            viewModel: LinkProviderViewModel(
                interactor: interactor,
                router: CoreRouter(
                    router: router,
                    coreBuilder: self
                ),
                usageOption: .createAccount
            )
        )
        .asAnyView()
    }

    func signInView(router: Router, onDidSignIn: ((Bool) -> Void)?) -> AnyView {
        LinkProviderView(
            viewModel: LinkProviderViewModel(
                interactor: interactor,
                router: CoreRouter(
                    router: router,
                    coreBuilder: self
                ),
                usageOption: .signIn,
                onDidSignIn: onDidSignIn
            )
        )
        .asAnyView()
    }

    func devSettingsView(router: Router) -> AnyView {
        DevSettingsView(
            viewModel: DevSettingsViewModel(
                interactor: interactor,
                router: CoreRouter(
                    router: router,
                    coreBuilder: self
                )
            )
        )
        .asAnyView()
    }

    func onboardingIntroView(router: Router) -> AnyView {
        OnboardingIntroView(
            viewModel: OnboardingIntroViewModel(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self)
            )
        )
        .asAnyView()
    }

    func onboardingCommunityView(router: Router) -> AnyView {
        OnboardingCommunityView(
            viewModel: OnboardingCommunityViewModel(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self)
            )
        )
        .asAnyView()
    }

    func onboardingColorView(router: Router) -> AnyView {
        OnboardingColorView(
            viewModel: OnboardingColorViewModel(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self)
            )
        )
        .asAnyView()
    }

    func onboardingCompletedView(router: Router, selectedColor: Color = .accentColor) -> AnyView {
        OnboardingCompletedView(
            viewModel: OnboardingCompletedViewModel(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self),
                selectedColor: selectedColor
            )
        )
        .asAnyView()
    }
}
