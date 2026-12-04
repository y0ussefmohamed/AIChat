//
//  RootBuilder.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import SwiftUI
import Foundation

@MainActor
protocol Builder {
    func build() -> AnyView
}

@MainActor
struct RootBuilder: Builder {
    let interactor: RootInteractor
    let loggedInRIB: () -> any Builder
    let loggedOutRIB: () -> any Builder

    func build() -> AnyView {
        appView().asAnyView()
    }

    private func appView() -> some View {
        AppView(
            presenter: AppPresenter(interactor: interactor),
            tabBarView: {
                loggedInRIB().build()
            },
            welcomeView: {
                loggedOutRIB().build()
            }
        )
    }
}
