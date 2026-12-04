//
//  RootInteractor.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
struct RootInteractor {
    private let authManager: AuthManager
    private let userManager: UserManager
    private let logManager: LogManager
    private let appState: AppState

    init(container: DependencyContainer) {
        self.authManager = container.resolve(AuthManager.self)!
        self.userManager = container.resolve(UserManager.self)!
        self.logManager = container.resolve(LogManager.self)!
        self.appState = container.resolve(AppState.self)!
    }

    // MARK: - AppState

    var showTabBar: Bool {
        appState.showTabBar
    }

    // MARK: - AuthManager

    var auth: UserAuthInfo? {
        authManager.auth
    }

    func signInAnonymously() async throws -> (user: UserAuthInfo, isNewUser: Bool) {
        try await authManager.signInAnonymously()
    }

    // MARK: - UserManager

    func logIn(auth: UserAuthInfo, isNewUser: Bool) async throws {
        try await userManager.logIn(auth: auth, isNewUser: isNewUser)
    }

    // MARK: - LogManager

    func trackEvent(event: any LoggableEvent) {
        logManager.trackEvent(event: event)
    }
}
