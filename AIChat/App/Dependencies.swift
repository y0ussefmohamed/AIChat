//
//  Dependencies.swift
//  AIChat
//
//  Created by Youssef Mohamed on 29/06/2026.
//
import Foundation
import Firebase
import SwiftUI

enum BuildConfiguration {
    case mock(isSignedIn: Bool), dev, production

    func configure() {
        switch self {
        case .mock:
            break // Doesn't need a configuration

        case .dev:
            let plist = Bundle.main.path(forResource: "GoogleService-Info-Dev", ofType: "plist")!
            let options = FirebaseOptions(contentsOfFile: plist)!
            FirebaseApp.configure(options: options)
            
        case .production:
            let plist = Bundle.main.path(forResource: "GoogleService-Info-Prod", ofType: "plist")!
            let options = FirebaseOptions(contentsOfFile: plist)!
            FirebaseApp.configure(options: options)
        }
    }
}

@MainActor
struct Dependencies {
    let container: DependencyContainer
    let logManager: LogManager

    // swiftlint:disable:next function_body_length
    init(buildConfig: BuildConfiguration) {
        let container = DependencyContainer()
        let logManager: LogManager

        switch buildConfig {
        case .mock(isSignedIn: let isSignedIn):
            logManager = LogManager(services: [ConsoleService(printParams: false)])

            container.register(AuthManager.self) {
                AuthManager(service: MockAuthService(user: isSignedIn ? .mock() : nil), logManager: logManager)
            }
            container.register(UserManager.self) {
                UserManager(services: MockUserServicesContainer(user: isSignedIn ? .mock : nil), logManager: logManager)
            }
            container.register(AIManager.self) {
                AIManager(aiServices: MockAIServices())
            }
            container.register(AvatarManager.self) {
                AvatarManager(services: MockAvatarServices())
            }
            container.register(ChatManager.self) {
                ChatManager(service: MockChatService())
            }
            container.register(ABTestManager.self) {
                ABTestManager(
                    service: MockABTestService(
                        createAccountTest: true,
                        onboardingCommunityTest: true,
                        categoryRowTest: .default
                    ),
                    logManager: logManager
                )
            }
            container.register(AppState.self) {
                AppState(showTabBar: isSignedIn)
            }

        case .dev:
            logManager = LogManager(
                services: [
                    ConsoleService(printParams: true),
                    FirebaseAnalyticsService(),
                    MixpanelService(token: Secrets.mixpanelToken, loggingEnabled: true),
                    FirebaseCrashlyticsService()
                ]
            )

            container.register(AuthManager.self) {
                AuthManager(service: FirebaseAuthServices(), logManager: logManager)
            }
            container.register(UserManager.self) {
                UserManager(services: ProductionUserServicesContainer(), logManager: logManager)
            }
            container.register(AIManager.self) {
                AIManager(aiServices: ProductionAIServices())
            }
            container.register(AvatarManager.self) {
                AvatarManager(services: ProductionAvatarServices())
            }
            container.register(ChatManager.self) {
                ChatManager(service: FirebaseChatService())
            }
            container.register(ABTestManager.self) {
                ABTestManager(service: LocalABTestService(), logManager: logManager)
            }
            container.register(AppState.self) {
                AppState()
            }

        case .production:
            logManager = LogManager(services: [
                FirebaseAnalyticsService(),
                MixpanelService(token: Secrets.mixpanelToken, loggingEnabled: false),
                FirebaseCrashlyticsService()
            ])

            container.register(AuthManager.self) {
                AuthManager(service: FirebaseAuthServices(), logManager: logManager)
            }
            container.register(UserManager.self) {
                UserManager(services: ProductionUserServicesContainer(), logManager: logManager)
            }
            container.register(AIManager.self) {
                AIManager(aiServices: ProductionAIServices())
            }
            container.register(AvatarManager.self) {
                AvatarManager(services: ProductionAvatarServices())
            }
            container.register(ChatManager.self) {
                ChatManager(service: FirebaseChatService())
            }
            container.register(ABTestManager.self) {
                ABTestManager(service: FirebaseABTestService(logManager: logManager), logManager: logManager)
            }
            container.register(AppState.self) {
                AppState()
            }
        }

        container.register(LogManager.self, service: logManager)
        container.register(PushManager.self) {
            PushManager()
        }

        self.logManager = logManager
        self.container = container
    }
}

@MainActor
@Observable
class DependencyContainer {
    /// Cached instances (ignored by Observation so lazy caching during View body won't trigger redraw warnings)
    @ObservationIgnored private var services: [String: Any] = [:]
    @ObservationIgnored private var factories: [String: () -> Any] = [:]

    /// Eager registration: stores an already-created instance directly
    func register<T>(_ type: T.Type, service: T) {
        let key = "\(type)"
        services[key] = service
        factories[key] = nil
    }

    /// Lazy registration: stores the factory closure and waits until the first `resolve` call to build the instance
    func register<T>(_ type: T.Type, service: @escaping () -> T) {
        let key = "\(type)"
        services[key] = nil
        factories[key] = service
    }

    /// Returns the cached instance, or builds & caches it once from its registered factory
    func resolve<T>(_ type: T.Type) -> T? {
        let key = "\(type)"
        if let existing = services[key] as? T {
            return existing
        }

        if let factory = factories[key], let created = factory() as? T {
            services[key] = created
            factories[key] = nil

            return created
        }

        return nil
    }
}


@MainActor
final class DevPreview {
    static let shared = DevPreview()

    let authManager: AuthManager
    let userManager: UserManager
    let aiManager: AIManager
    let avatarManager: AvatarManager
    let chatManager: ChatManager
    let logManager: LogManager
    let pushManager: PushManager
    let abTestManager: ABTestManager
    let appState: AppState

    init(showTabBar: Bool = true) {
        self.logManager = LogManager(services: [ConsoleService(printParams: false)])
        self.authManager = AuthManager(service: MockAuthService(user: .mock()), logManager: logManager)
        self.userManager = UserManager(services: MockUserServicesContainer(user: .mock), logManager: logManager)
        self.aiManager = AIManager(aiServices: MockAIServices())
        self.avatarManager = AvatarManager(services: MockAvatarServices())
        self.chatManager = ChatManager(service: MockChatService())
        self.pushManager = PushManager()
        self.abTestManager = ABTestManager(service: MockABTestService(createAccountTest: true, onboardingCommunityTest: true, categoryRowTest: .default), logManager: logManager)
        self.appState = AppState(showTabBar: showTabBar)
    }

    /// Returns a fresh container on every access, so previews can register
    /// overrides (e.g. a slow AvatarManager) without affecting other previews.
    var container: DependencyContainer {
        let container = DependencyContainer()
        container.register(AuthManager.self, service: authManager)
        container.register(UserManager.self, service: userManager)
        container.register(AIManager.self, service: aiManager)
        container.register(AvatarManager.self, service: avatarManager)
        container.register(ChatManager.self, service: chatManager)
        container.register(LogManager.self, service: logManager)
        container.register(PushManager.self, service: pushManager)
        container.register(ABTestManager.self, service: abTestManager)
        container.register(AppState.self, service: appState)
        return container
    }

    var rootBuilder: RootBuilder {
        let container = container
        return RootBuilder(
            interactor: RootInteractor(container: container),
            loggedInRIB: {
                CoreBuilder(interactor: CoreInteractor(container: container))
            },
            loggedOutRIB: {
                OnboardingBuilder(interactor: OnboardingInteractor(container: container))
            }
        )
    }

    var coreBuilder: CoreBuilder {
        CoreBuilder(interactor: CoreInteractor(container: container))
    }

    var onboardingBuilder: OnboardingBuilder {
        OnboardingBuilder(interactor: OnboardingInteractor(container: container))
    }
}
