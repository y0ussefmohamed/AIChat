//
//  OnboardingInteractor.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation

@MainActor
struct OnboardingInteractor {
    private let authManager: AuthManager
    private let userManager: UserManager
    private let logManager: LogManager
    private let abTestManager: ABTestManager
    private let appState: AppState

    init(container: DependencyContainer) {
        self.authManager = container.resolve(AuthManager.self)!
        self.userManager = container.resolve(UserManager.self)!
        self.logManager = container.resolve(LogManager.self)!
        self.abTestManager = container.resolve(ABTestManager.self)!
        self.appState = container.resolve(AppState.self)!
    }

    // MARK: - AppState

    func updateAppState(showTabBar: Bool) {
        appState.updateViewState(showTabBar: showTabBar)
    }

    // MARK: - AuthManager

    func signInApple() async throws -> (user: UserAuthInfo, isNewUser: Bool) {
        try await authManager.signInApple()
    }

    func signInEmail(email: String, password: String) async throws -> (user: UserAuthInfo, isNewUser: Bool) {
        try await authManager.signInEmail(email: email, password: password)
    }

    func createAccountEmail(email: String, password: String) async throws -> (user: UserAuthInfo, isNewUser: Bool) {
        try await authManager.createAccountEmail(email: email, password: password)
    }

    // MARK: - UserManager

    var currentUser: UserModel? {
        userManager.currentUser
    }

    func logIn(auth: UserAuthInfo, isNewUser: Bool) async throws {
        try await userManager.logIn(auth: auth, isNewUser: isNewUser)
    }

    func markOnboardingAsCompleted(profileColorHex: String, defaultCharacter: String?) async throws {
        try await userManager.markOnboardingAsCompleted(profileColorHex: profileColorHex,
                                                        defaultCharacter: defaultCharacter)
    }

    // MARK: - LogManager

    func trackEvent(event: any LoggableEvent) {
        logManager.trackEvent(event: event)
    }

    // MARK: - ABTestManager

    var activeTests: ActiveABTests {
        abTestManager.activeTests
    }
}
