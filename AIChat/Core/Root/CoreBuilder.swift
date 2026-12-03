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

    func showCategoryListView(delegate: CategoryListViewDelegate) {
        router.showScreen(segueOption: .push) { router in
            coreBuilder.categoryListView(router: router, delegate: delegate)
        }
    }

    func showChatView(avatarId: String) {
        router.showScreen(segueOption: .push) { _ in
            coreBuilder.chatView(avatarId: avatarId)
        }
    }

    func showSignInSheet(onDidSignIn: ((Bool) -> Void)?) {
        router.showScreen(segueOption: .sheet) { _ in
            coreBuilder.signInView(onDidSignIn: onDidSignIn)
        }
    }

    func showDevSettings() {
        router.showScreen(segueOption: .sheet) { _ in
            coreBuilder.devSettingsView()
        }
    }

    func showCreateAccountView() {
        router.showScreen(segueOption: .sheet) { _ in
            coreBuilder.createAccountView()
        }
    }

    func showCreateAvatarView() {
        router.showScreen(segueOption: .fullScreenCover) { _ in
            coreBuilder.createAvatarView()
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


    // MARK: Alerts
    func showAlert(alert: AnyAppAlert) {
        router.showAlert(.alert, title: alert.title, subtitle: alert.subtitle, buttons: alert.buttons)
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
                    screenView: userChatsView
                ),
                TabBarScreen(
                    tag: .profile,
                    labelTitle: "Profile",
                    labelSystemImage: "person.fill",
                    screenView: { _ in profileView() }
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

    func chatView(avatarId: String) -> AnyView {
        ChatView(
            viewModel: ChatViewModel(
                interactor: interactor,
                avatarId: avatarId
            )
        )
        .asAnyView()
    }

    func createAvatarView() -> AnyView {
        CreateAvatarView(
            viewModel: CreateAvatarViewModel(interactor: interactor)
        )
        .asAnyView()
    }

    func profileView() -> AnyView {
        ProfileView(
            viewModel: ProfileViewModel(interactor: interactor),
            chatView: chatView,
            settingsView: settingsView,
            createAvatarView: createAvatarView
        )
        .asAnyView()
    }

    func settingsView() -> AnyView {
        SettingsView(
            viewModel: SettingsViewModel(interactor: interactor),
            createAccountView: createAccountView
        )
        .asAnyView()
    }

    func userChatsView(selectedTab: Binding<AppTap>) -> AnyView {
        UserChatsView(
            viewModel: UserChatsViewModel(interactor: interactor),
            selectedTab: selectedTab,
            chatView: chatView,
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

    func createAccountView() -> AnyView {
        LinkProviderView(
            viewModel: LinkProviderViewModel(
                interactor: interactor,
                usageOption: .createAccount
            )
        )
        .asAnyView()
    }

    func signInView(onDidSignIn: ((Bool) -> Void)?) -> AnyView {
        LinkProviderView(
            viewModel: LinkProviderViewModel(
                interactor: interactor,
                usageOption: .signIn
            ),
            onDidSignIn: onDidSignIn
        )
        .asAnyView()
    }

    func devSettingsView() -> AnyView {
        DevSettingsView(
            viewModel: DevSettingsViewModel(interactor: interactor)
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
