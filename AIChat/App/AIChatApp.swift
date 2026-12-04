//
//  AIChatApp.swift
//  AIChat
//
//  Created by Youssef Mohamed on 02/03/2026.
//

import SwiftUI
import FirebaseCore

class AppDelegate: NSObject, UIApplicationDelegate {
    var dependencies: Dependencies!
    var imageURLOverride: URL?
    var builder: RootBuilder!

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {

        let config: BuildConfiguration

        #if MOCK
        config = .mock(isSignedIn: false)
        #elseif DEV
        config = .dev
        #else
        config = .production
        #endif

        config.configure()
        
        #if MOCK
        if let configuration = UITestConfiguration.current {
            dependencies = Dependencies(uiTestConfiguration: configuration)
            imageURLOverride = configuration.imageURL
        } else {
            dependencies = Dependencies(buildConfig: config)
        }
        #else
        dependencies = Dependencies(buildConfig: config)
        #endif

        let container = dependencies.container
        builder = RootBuilder(
            interactor: RootInteractor(container: container),
            loggedInRIB: {
                CoreBuilder(interactor: CoreInteractor(container: container))
            },
            loggedOutRIB: {
                OnboardingBuilder(interactor: OnboardingInteractor(container: container))
            }
        )
        return true
    }
}

@main
struct AIChatApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    var body: some Scene {
        WindowGroup {
            delegate.builder.build()
                .environment(delegate.dependencies.logManager)
                .environment(\.imageURLOverride, delegate.imageURLOverride)
        }
    }
}
