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
struct CoreBuilder: Builder {
    let interactor: CoreInteractor

    func build() -> AnyView {
        tabBarView()
    }

    func tabBarView() -> AnyView {
        TabBarView(
            tabs: [
                TabBarScreen(
                    tag: .explore,
                    labelTitle: "Explore",
                    labelSystemImage: "eyes",
                    screenView: { _ in
                        GlobalRouterView { router in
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
                        GlobalRouterView { router in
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
                        GlobalRouterView { router in
                            profileView(router: router)
                        }
                        .asAnyView()
                    }
                )
            ]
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
                        builder: self
                    )
                )
        )
        .asAnyView()
    }

    func categoryListView(router: Router, delegate: CategoryListViewDelegate) -> AnyView {
        CategoryListView(
            presenter: CategoryListPresenter(
                interactor: interactor,
                router: CoreRouter(router: router, builder: self)
            ),
            delegate: delegate
        )
        .asAnyView()
    }

    func chatView(router: Router, avatarId: String) -> AnyView {
        ChatView(
            presenter: ChatPresenter(
                interactor: interactor,
                router: CoreRouter(router: router, builder: self),
                avatarId: avatarId
            )
        )
        .asAnyView()
    }

    func createAvatarView(router: Router) -> AnyView {
        CreateAvatarView(
            presenter: CreateAvatarPresenter(
                interactor: interactor,
                router: CoreRouter(router: router, builder: self)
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
                    builder: self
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
                    builder: self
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
                    builder: self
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
                    builder: self
                ),
                usageOption: .createAccount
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
                    builder: self
                )
            )
        )
        .asAnyView()
    }

    func aboutView(router: Router) -> AnyView {
        AboutView(
            presenter: AboutPresenter(
                interactor: interactor,
                router: CoreRouter(router: router, builder: self)
            )
        )
        .asAnyView()
    }
}
