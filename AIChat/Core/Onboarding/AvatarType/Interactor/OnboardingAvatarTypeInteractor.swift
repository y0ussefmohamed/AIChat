//
//  OnboardingAvatarTypeInteractor.swift
//  AIChat
//
//  Created by Youssef Mohamed on 05/12/2026.
//

import Foundation

@MainActor
protocol OnboardingAvatarTypeInteractor {
    func trackEvent(event: any LoggableEvent)
}
extension OnboardingInteractor: OnboardingAvatarTypeInteractor {}
