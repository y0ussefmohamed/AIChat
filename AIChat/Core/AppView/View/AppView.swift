//
//  AppView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 03/03/2026.
//

import SwiftUI
import SwiftfulUtilities

struct AppView: View {
    @State var presenter: AppPresenter
    var tabBarView: () -> AnyView
    var welcomeView: () -> AnyView

    var body: some View {
        RootView(
            delegate: RootDelegate(
                onApplicationDidAppear: nil,
                onApplicationWillEnterForeground: { _ in
                    Task {
                        await presenter.checkUserStatus()
                    }
                },
                onApplicationDidBecomeActive: nil,
                onApplicationWillResignActive: nil,
                onApplicationDidEnterBackground: nil,
                onApplicationWillTerminate: nil)
        ) {
            AppViewBuilder(
                showTabBar: presenter.showTabBar,
                tabbarView: {
                    tabBarView()
                },
                onboardingView: {
                    welcomeView()
            })
            .screenAppearAnalytics(viewName: "AppView")
            .task {
                await presenter.checkUserStatus()
            }
            .task {
                await presenter.showATTPromptIfNeeded()
            }
            .onChange(of: presenter.showTabBar) { _, showTabBar in
                /// if user signedOut\deletedAccount then create a new anonymous account
                if !showTabBar {
                    Task {
                        await presenter.checkUserStatus()
                    }
                }
            }
        }
    }
}

#Preview("Tabbar") {
    let container = DevPreview.shared.container
    container.register(AppState.self, service: AppState(showTabBar: true))
    let builder = RootBuilder(
        interactor: RootInteractor(container: container),
        loggedInRIB: {
            CoreBuilder(interactor: CoreInteractor(container: container))
        },
        loggedOutRIB: {
            OnboardingBuilder(interactor: OnboardingInteractor(container: container))
        }
    )

    return builder.build()
        .previewEnvironment()
}

#Preview("Onboarding") {
    let container = DevPreview.shared.container
    container.register(AppState.self, service: AppState(showTabBar: false))
    let builder = RootBuilder(
        interactor: RootInteractor(container: container),
        loggedInRIB: {
            CoreBuilder(interactor: CoreInteractor(container: container))
        },
        loggedOutRIB: {
            OnboardingBuilder(interactor: OnboardingInteractor(container: container))
        }
    )

    return builder.build()
        .previewEnvironment()
}
