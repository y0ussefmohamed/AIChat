//
//  AppView.swift
//  AIChat
//
//  Created by Youssef Mohamed on 03/03/2026.
//

import SwiftUI
import SwiftfulUtilities

struct AppView: View {
    @Environment(CoreBuilder.self) private var coreBuilder
    @State var viewModel: AppViewModel

    var body: some View {
        RootView(
            delegate: RootDelegate(
                onApplicationDidAppear: nil,
                onApplicationWillEnterForeground: { _ in
                    Task {
                        await viewModel.checkUserStatus()
                    }
                },
                onApplicationDidBecomeActive: nil,
                onApplicationWillResignActive: nil,
                onApplicationDidEnterBackground: nil,
                onApplicationWillTerminate: nil)
        ) {
            AppViewBuilder(
                showTabBar: viewModel.showTabBar,
                tabbarView: {
                    coreBuilder.tabBarView()
                },
                onboardingView: {
                    coreBuilder.welcomeView()
            })
            .screenAppearAnalytics(viewName: "AppView")
            .task {
                await viewModel.checkUserStatus()
            }
            .task {
                await viewModel.showATTPromptIfNeeded()
            }
            .onChange(of: viewModel.showTabBar) { _, showTabBar in
                /// if user signedOut\deletedAccount then create a new anonymous account
                if !showTabBar {
                    Task {
                        await viewModel.checkUserStatus()
                    }
                }
            }
        }
    }
}

#Preview("Tabbar") {
    let container = DevPreview.shared.container
    container.register(AppState.self, service: AppState(showTabBar: true))
    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))

    return coreBuilder.appView()
        .previewEnvironment()
        .environment(coreBuilder)
}

#Preview("Onboarding") {
    let container = DevPreview.shared.container
    container.register(AppState.self, service: AppState(showTabBar: false))
    let coreBuilder = CoreBuilder(interactor: CoreInteractor(container: container))

    return coreBuilder.appView()
        .previewEnvironment()
        .environment(coreBuilder)
}
