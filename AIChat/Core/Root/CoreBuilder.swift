//
//  CoreBuilder.swift
//  AIChat
//
//  Created by Youssef Mohamed on 01/12/2026.
//

import Foundation
import SwiftUI
import Observation

@Observable
@MainActor
class CoreBuilder {
    let interactor: CoreInteractor

    init (interactor: CoreInteractor) {
        self.interactor = interactor
    }

    func appView() -> some View {
        AppView(
            viewModel: AppViewModel(interactor: interactor)
        )
    }

    func tabBarView() -> some View {
        TabBarView()
    }

    func welcomeView() -> some View {
        WelcomeView(
            viewModel: WelcomeViewModel(interactor: interactor)
        )
    }

    func exploreView() -> some View {
        ExploreView(
            viewModel: ExploreViewModel(interactor: interactor)
        )
    }

    func categoryListView(delegate: CategoryListViewDelegate) -> some View {
        CategoryListView(
            viewModel: CategoryListViewModel(interactor: interactor),
            delegate: delegate
        )
    }

    func chatView(avatarId: String) -> some View {
        ChatView(
            viewModel: ChatViewModel(
                interactor: interactor,
                avatarId: avatarId
            )
        )
    }

    func createAvatarView() -> some View {
        CreateAvatarView(
            viewModel: CreateAvatarViewModel(interactor: interactor)
        )
    }

    func profileView() -> some View {
        ProfileView(
            viewModel: ProfileViewModel(interactor: interactor)
        )
    }

    func settingsView() -> some View {
        SettingsView(
            viewModel: SettingsViewModel(interactor: interactor)
        )
    }

    func userChatsView(selectedTab: Binding<AppTap>) -> some View {
        UserChatsView(
            viewModel: UserChatsViewModel(interactor: interactor),
            selectedTab: selectedTab
        )
    }

    func chatRowCellView(delegate: ChatRowCellViewDelegate) -> some View {
        ChatRowCellViewBuilder(
            viewModel: ChatRowCellViewModel(
                interactor: interactor,
                chatId: delegate.chatId,
                avatarId: delegate.avatarId
            )
        )
    }

    func createAccountView() -> some View {
        LinkProviderView(
            viewModel: LinkProviderViewModel(
                interactor: interactor,
                usageOption: .createAccount
            )
        )
    }

    func signInView(onDidSignIn: ((Bool) -> Void)?) -> some View {
        LinkProviderView(
            viewModel: LinkProviderViewModel(
                interactor: interactor,
                usageOption: .signIn
            ),
            onDidSignIn: onDidSignIn
        )
    }

    func devSettingsView() -> some View {
        DevSettingsView(
            viewModel: DevSettingsViewModel(interactor: interactor)
        )
    }

    func onboardingIntroView(onNavigate: @escaping (NavigationOnboardingPathOption) -> Void) -> some View {
        OnboardingIntroView(
            viewModel: OnboardingIntroViewModel(interactor: interactor),
            onNavigate: onNavigate
        )
    }

    func onboardingCommunityView(onNavigate: @escaping (NavigationOnboardingPathOption) -> Void) -> some View {
        OnboardingCommunityView(
            viewModel: OnboardingCommunityViewModel(interactor: interactor),
            onNavigate: onNavigate
        )
    }

    func onboardingColorView(onNavigate: @escaping (NavigationOnboardingPathOption) -> Void) -> some View {
        OnboardingColorView(
            viewModel: OnboardingColorViewModel(interactor: interactor),
            onNavigate: onNavigate
        )
    }

    func onboardingCompletedView(selectedColor: Color = .accentColor) -> some View {
        OnboardingCompletedView(
            viewModel: OnboardingCompletedViewModel(
                interactor: interactor,
                selectedColor: selectedColor
            )
        )
    }
}
