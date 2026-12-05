//
//  OnboardingBuilder.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation
import SwiftUI
import JoeRouting

@MainActor
struct OnboardingBuilder: Builder {
    let interactor: OnboardingInteractor

    func build() -> AnyView {
        GlobalRouterView { router in
            welcomeView(router: router)
        }
        .asAnyView()
    }

    func welcomeView(router: Router) -> AnyView {
        WelcomeView(
            presenter: WelcomePresenter(
                interactor: interactor,
                router: OnboardingRouter(
                    router: router,
                    builder: self
                )
            )
        )
        .asAnyView()
    }

    func signInView(router: Router, onDidSignIn: ((Bool) -> Void)?) -> AnyView {
        LinkProviderView(
            presenter: LinkProviderPresenter(
                interactor: interactor,
                router: OnboardingRouter(
                    router: router,
                    builder: self
                ),
                usageOption: .signIn,
                onDidSignIn: onDidSignIn
            )
        )
        .asAnyView()
    }

    func onboardingIntroView(router: Router) -> AnyView {
        OnboardingIntroView(
            presenter: OnboardingIntroPresenter(
                interactor: interactor,
                router: OnboardingRouter(router: router, builder: self)
            )
        )
        .asAnyView()
    }

    func onboardingCommunityView(router: Router) -> AnyView {
        OnboardingCommunityView(
            presenter: OnboardingCommunityPresenter(
                interactor: interactor,
                router: OnboardingRouter(router: router, builder: self)
            )
        )
        .asAnyView()
    }

    func onboardingColorView(router: Router) -> AnyView {
        OnboardingColorView(
            presenter: OnboardingColorPresenter(
                interactor: interactor,
                router: OnboardingRouter(router: router, builder: self)
            )
        )
        .asAnyView()
    }

    func onboardingAvatarTypeView(router: Router, selectedColor: Color) -> AnyView {
        OnboardingAvatarTypeView(
            presenter: OnboardingAvatarTypePresenter(
                interactor: interactor,
                router: OnboardingRouter(router: router, builder: self),
                selectedColor: selectedColor
            )
        )
        .asAnyView()
    }

    func onboardingCompletedView(router: Router, selectedColor: Color = .accentColor,
                                 defaultCharacter: String?) -> AnyView {
        OnboardingCompletedView(
            presenter: OnboardingCompletedPresenter(
                interactor: interactor,
                router: OnboardingRouter(router: router, builder: self),
                selectedColor: selectedColor,
                selectedDefaultCharacter: defaultCharacter
            )
        )
        .asAnyView()
    }
}
