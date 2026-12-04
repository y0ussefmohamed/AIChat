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
        config = .mock(isSignedIn: true)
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

        builder = RootBuilder(
            interactor: RootInteractor(container: dependencies.container),
            loggedInRIB: CoreBuilder(interactor: CoreInteractor(container: dependencies.container)),
            loggedOutRIB: OnboardingBuilder(interactor: OnboardingInteractor(container: dependencies.container))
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
