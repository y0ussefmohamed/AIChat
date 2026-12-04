//
//  RootRouter.swift
//  AIChat
//
//  Created by Youssef Mohamed on 04/12/2026.
//

import Foundation
import JoeRouting

@MainActor
struct RootRouter: GlobalRouter {
    let router: Router
    let builder: RootBuilder

    /// Root-level router for `AppView`, kept for RIB symmetry (Router / Interactor / Builder).
    /// Currently unused because `AppView` only switches between `CoreBuilder` and `OnboardingBuilder`
    /// via `AppState.showTabBar`.
    ///
    /// Use `RootRouter` when `AppView` needs app-wide navigation or overlays above both flows, such as:
    /// - Global alerts or modals (e.g., auth errors, announcements, or maintenance notices)
    /// - Force-update or biometric lock full-screen covers
    /// - App-wide deep link routing
}
