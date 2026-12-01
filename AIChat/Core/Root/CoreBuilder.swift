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

    func exploreView() -> some View {
        ExploreView(
            viewModel: ExploreViewModel(interactor: interactor)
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
}
