//
//  CoreBuilder.swift
//  AIChat
//
//  Created by Youssef Mohamed on 01/12/2026.
//

import Foundation
import SwiftUI
import JoeRouting

@MainActor
struct CoreBuilder {
    let interactor: CoreInteractor

    func appView() -> some View {
        AppView(
            presenter: AppPresenter(interactor: interactor),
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
            presenter: WelcomePresenter(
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
            presenter:
                ExplorePresenter(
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
            presenter: CategoryListPresenter(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self)
            ),
            delegate: delegate
        )
        .asAnyView()
    }

    func chatView(router: Router, avatarId: String) -> AnyView {
        ChatView(
            presenter: ChatPresenter(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self),
                avatarId: avatarId
            )
        )
        .asAnyView()
    }

    func createAvatarView(router: Router, onDidCreateAvatar: (() -> Void)? = nil) -> AnyView {
        CreateAvatarView(
            presenter: CreateAvatarPresenter(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self),
                onDidCreateAvatar: onDidCreateAvatar
            )
        )
        .asAnyView()
    }

    func profileView(router: Router) -> AnyView {
        ProfileView(
            presenter: ProfilePresenter(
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
            presenter: SettingsPresenter(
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
            presenter: UserChatsPresenter(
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
            presenter: ChatRowCellPresenter(
                interactor: interactor,
                chatId: delegate.chatId,
                avatarId: delegate.avatarId
            )
        )
        .asAnyView()
    }

    func createAccountView(router: Router) -> AnyView {
        LinkProviderView(
            presenter: LinkProviderPresenter(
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
            presenter: LinkProviderPresenter(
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
            presenter: DevSettingsPresenter(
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
            presenter: OnboardingIntroPresenter(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self)
            )
        )
        .asAnyView()
    }

    func onboardingCommunityView(router: Router) -> AnyView {
        OnboardingCommunityView(
            presenter: OnboardingCommunityPresenter(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self)
            )
        )
        .asAnyView()
    }

    func onboardingColorView(router: Router) -> AnyView {
        OnboardingColorView(
            presenter: OnboardingColorPresenter(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self)
            )
        )
        .asAnyView()
    }

    func onboardingCompletedView(router: Router, selectedColor: Color = .accentColor) -> AnyView {
        OnboardingCompletedView(
            presenter: OnboardingCompletedPresenter(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self),
                selectedColor: selectedColor
            )
        )
        .asAnyView()
    }

    func aboutView(router: Router) -> AnyView {
        AboutView(
            presenter: AboutPresenter(
                interactor: interactor,
                router: CoreRouter(router: router, coreBuilder: self)
            )
        )
        .asAnyView()
    }
}
